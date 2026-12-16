
import express from "express";
import dotenv from "dotenv";
import { clerkMiddleware } from "@clerk/express";
import fileUpload from "express-fileupload";
import path from "path";
import { createServer } from "http";
import cors from "cors";
import cron from "node-cron";
import fs from "fs";
import mongoose from "mongoose";

import { loadSecrets } from "./lib/secrets.js";
import { configureCloudinary } from "./lib/cloudinary.js";
import { connectDB } from "./lib/db.js";
import { initializeSocket } from "./lib/socket.js";

import userRoutes from "./routes/user.route.js";
import authRoutes from "./routes/auth.route.js";
import adminRoutes from "./routes/admin.route.js";
import songRoutes from "./routes/song.route.js";
import albumRoutes from "./routes/album.route.js";
import statsRoutes from "./routes/stat.route.js";
import searchRoutes from "./routes/search.route.js";

// Load local environment variables
dotenv.config();

const __dirname = path.resolve();
const app = express();
const PORT = process.env.PORT || 8080;

const httpServer = createServer(app);

initializeSocket(httpServer);

// CORS configuration
app.use(
  cors({
    origin: "http://localhost:3000",
    credentials: true,
  }),
);

app.use(express.json());

// Kubernetes Liveness Probe
app.get("/health/live", (req, res) => {
  return res.status(200).json({
    status: "UP",
  });
});

// Kubernetes Readiness Probe
app.get("/health/ready", (req, res) => {
  if (mongoose.connection.readyState === 1) {
    return res.status(200).json({
      status: "READY",
      database: "CONNECTED",
    });
  }

  return res.status(503).json({
    status: "NOT_READY",
    database: "DISCONNECTED",
  });
});

// Clerk authentication middleware
app.use(clerkMiddleware());

// File upload configuration
app.use(
  fileUpload({
    useTempFiles: true,
    tempFileDir: path.join(__dirname, "tmp"),
    createParentPath: true,
    limits: {
      fileSize: 10 * 1024 * 1024,
    },
  }),
);

// Temporary file cleanup
const tempDir = path.join(process.cwd(), "tmp");

cron.schedule("0 * * * *", () => {
  if (fs.existsSync(tempDir)) {
    fs.readdir(tempDir, (err, files) => {
      if (err) {
        console.log("error", err);
        return;
      }

      for (const file of files) {
        fs.unlink(path.join(tempDir, file), () => {});
      }
    });
  }
});

// Application API routes
app.use("/api/users", userRoutes);
app.use("/api/auth", authRoutes);
app.use("/api/admin", adminRoutes);
app.use("/api/songs", songRoutes);
app.use("/api/albums", albumRoutes);
app.use("/api/stats", statsRoutes);
app.use("/api/search", searchRoutes);

// Serve frontend in production
if (process.env.NODE_ENV === "production") {
  app.use(express.static(path.join(__dirname, "../frontend/dist")));

  app.get("*", (req, res) => {
    res.sendFile(
      path.resolve(__dirname, "../frontend", "dist", "index.html"),
    );
  });
}

// Global error handler
app.use((err, req, res, next) => {
  console.error("Request error:", err);

  res.status(500).json({
    message:
      process.env.NODE_ENV === "production"
        ? "Internal Server Error"
        : err.message,
  });
});

// Start application
const startServer = async () => {
  try {
    // Load runtime secrets from AWS Secrets Manager
    await loadSecrets();

    // Configure Cloudinary after loading runtime secrets
    configureCloudinary();

    // Establish MongoDB connection before accepting traffic
    await connectDB();

    httpServer.listen(PORT, () => {
      console.log(`Server is running on port ${PORT}`);
    });
  } catch (error) {
    console.error("Application startup failed:", error.message);
    process.exit(1);
  }
};

startServer();
