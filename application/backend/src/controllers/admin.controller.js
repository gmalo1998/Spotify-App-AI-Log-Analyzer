
import { Song } from "../models/song.model.js";
import { Album } from "../models/album.model.js";
import cloudinary from "../lib/cloudinary.js";
import { parseFile, parseBuffer } from "music-metadata";
import { createReadStream } from "node:fs";

const uploadToCloudinary = async (file, options = {}) => {
  try {
    let uploadSource;
    let filePath;

    // Determine upload source
    if (file.tempFilePath) {
      uploadSource = file.tempFilePath;
      filePath = file.tempFilePath;
    } else if (file.data || Buffer.isBuffer(file)) {
      uploadSource = file.data || file;
      filePath = null;
    } else {
      throw new Error("Invalid file format");
    }

    const uploadOptions = {
      resource_type: options.resource_type || "auto",
      folder: options.folder || "uploads",
      public_id: options.public_id,
      timeout: 120000,
      chunk_size: 6000000,
      ...options.uploadOptions,
    };

    // Upload main file
    console.log("Uploading main file...");

    let result;

    if (filePath && options.resource_type === "image") {
      result = await new Promise((resolve, reject) => {
        const uploadStream = cloudinary.uploader.upload_stream(
          uploadOptions,
          (error, uploadedResult) => {
            if (error) reject(error);
            else resolve(uploadedResult);
          },
        );

        const fileStream = createReadStream(filePath);

        fileStream.on("error", reject);
        fileStream.pipe(uploadStream);
      });
    } else {
      result = await cloudinary.uploader.upload(
        uploadSource,
        uploadOptions,
      );
    }

    console.log("Main file uploaded successfully");

    // Parse metadata
    console.log("Parsing metadata...");

    let metadata;

    if (filePath) {
      metadata = await parseFile(filePath);
    } else {
      metadata = await parseBuffer(uploadSource, {
        mimeType: file.mimetype || options.mimeType,
      });
    }

    console.log("Metadata parsed");

    // Upload embedded cover art
    let coverUrl = null;

    if (metadata.common.picture?.length > 0) {
      console.log(
        `Found ${metadata.common.picture.length} embedded image(s)`,
      );

      const picture = metadata.common.picture[0];

      console.log("Cover art details:", {
        format: picture.format,
        size: picture.data?.length,
        description: picture.description,
        type: picture.type,
      });

      try {
        if (!picture.data?.length) {
          throw new Error("Picture data is empty");
        }

        if (!picture.format) {
          throw new Error("Picture format is missing");
        }

        console.log("Uploading embedded cover art...");

        const coverResult = await new Promise((resolve, reject) => {
          const uploadStream = cloudinary.uploader.upload_stream(
            {
              resource_type: "image",
              folder: "album_covers",
              timeout: 120000,
            },
            (error, uploadedResult) => {
              if (error) reject(error);
              else resolve(uploadedResult);
            },
          );

          uploadStream.end(picture.data);
        });

        coverUrl = coverResult.secure_url;

        console.log("Embedded cover art uploaded successfully");
      } catch (coverError) {
        console.error("Failed to upload embedded cover art:", {
          message: coverError.message,
          name: coverError.name,
          code: coverError.code,
        });
      }
    } else {
      console.log("No embedded cover art found in file");
    }

    return {
      fileUrl: result.secure_url,
      publicId: result.public_id,
      coverUrl,
      metadata: {
        title: metadata.common?.title,
        artist: metadata.common?.artist,
        album: metadata.common?.album,
        year: metadata.common?.year,
        genre: metadata.common?.genre,
        duration: metadata.format?.duration,
      },
    };
  } catch (error) {
    console.error("Cloudinary upload error:", {
      message: error.message,
      name: error.name,
      code: error.code,
      http_code: error.error?.http_code,
      error_message: error.error?.message,
    });

    if (error.error?.http_code === 499) {
      throw new Error(
        "Upload timeout - file may be too large or connection is slow",
      );
    }

    throw new Error(
      "Error when uploading to cloudinary: " + error.message,
    );
  }
};

const DEFAULT_COVER_URL =
  "https://res.cloudinary.com/dotodoxd8/image/upload/v1769277240/default-cover_dlpbki.png";

export const createSong = async (req, res, next) => {
  try {
    if (!req.files?.audioFile) {
      return res.status(400).json({
        message: "Please upload an audio file",
      });
    }

    const audioFile = req.files.audioFile;
    const imageFile = req.files.imageFile;

    console.log(
      "Audio file size:",
      (audioFile.size / 1024 / 1024).toFixed(2),
      "MB",
    );

    if (imageFile) {
      console.log(
        "Image file size:",
        (imageFile.size / 1024 / 1024).toFixed(2),
        "MB",
      );
    }

    // Upload audio and extract metadata
    const audioResult = await uploadToCloudinary(audioFile, {
      folder: "songs",
      resource_type: "auto",
    });

    // Prepare song metadata
    const title =
      req.body.title ||
      audioResult.metadata?.title ||
      audioFile.name.replace(/\.[^/.]+$/, "") ||
      "Untitled Song";

    const artist =
      req.body.artist ||
      audioResult.metadata?.artist?.[0] ||
      audioResult.metadata?.artist ||
      "Unknown Artist";

    const album =
      req.body.album ||
      audioResult.metadata?.album ||
      null;

    const year =
      req.body.year ||
      audioResult.metadata?.year ||
      null;

    const genre =
      req.body.genre ||
      audioResult.metadata?.genre?.[0] ||
      audioResult.metadata?.genre ||
      null;

    const duration = audioResult.metadata?.duration || 0;

    // Handle album cover
    let imgUrl;

    if (imageFile) {
      const imageResult = await uploadToCloudinary(imageFile, {
        folder: "album_covers",
        resource_type: "image",
      });

      imgUrl = imageResult.fileUrl;
    } else if (audioResult.coverUrl) {
      imgUrl = audioResult.coverUrl;
    } else {
      imgUrl = DEFAULT_COVER_URL;
    }

    // Create song document
    const song = new Song({
  title,
  artist,
  audioUrl: audioResult.fileUrl,
  imgUrl,
  duration,
  albumId: req.body.albumId || null,
});

    await song.save();

    // Add song to album
    if (req.body.albumId) {
      await Album.findByIdAndUpdate(
        req.body.albumId,
        { $push: { songs: song._id } },
      );
    }

    res.status(201).json(song);
  } catch (error) {
    console.error("Error in createSong:", error);
    next(error);
  }
};

export const deleteSong = async (req, res, next) => {
  try {
    const { id } = req.params;

    const song = await Song.findById(id);

    if (!song) {
      return res.status(404).json({
        message: "Song not found",
      });
    }

    if (song.albumId) {
      await Album.findByIdAndUpdate(
        song.albumId,
        { $pull: { songs: song._id } },
      );
    }

    await song.deleteOne();

    res.status(200).json({
      message: "Song deleted successfully",
    });
  } catch (error) {
    next(error);
  }
};

export const createAlbum = async (req, res, next) => {
  try {
    const { title, artist, releaseDate } = req.body;
    const imageFile = req.files?.imageFile;

    if (!imageFile) {
      return res.status(400).json({
        message: "Please upload an album image",
      });
    }

    if (!title || !artist || !releaseDate) {
      return res.status(400).json({
        message: "Title, artist and release date are required",
      });
    }

    const imageResult = await uploadToCloudinary(imageFile, {
      folder: "album_covers",
      resource_type: "image",
    });

    const album = new Album({
      title,
      artist,
      releaseDate: Number(releaseDate),
      imageUrl: imageResult.fileUrl,
    });

    await album.save();

    res.status(201).json(album);
  } catch (error) {
    console.error("Error in createAlbum:", error);
    next(error);
  }
};

export const deleteAlbum = async (req, res, next) => {
  try {
    const { id } = req.params;

    const album = await Album.findById(id);

    if (!album) {
      return res.status(404).json({
        message: "Album not found",
      });
    }

    await Song.updateMany(
      { albumId: album._id },
      { $set: { albumId: null } },
    );

    await album.deleteOne();

    res.status(200).json({
      message: "Album deleted successfully",
    });
  } catch (error) {
    next(error);
  }
};
export const checkAdmin = async (req, res) => {
  return res.status(200).json({
    admin: true,
    message: "Admin access verified successfully",
  });
};
