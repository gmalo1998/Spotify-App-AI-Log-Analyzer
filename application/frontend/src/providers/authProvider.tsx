
import { axiosInstance } from "@/lib/axios";
import { useAuth } from "@clerk/react";
import { useEffect, useState } from "react";
import { Loader } from "lucide-react";
import { useAuthStore } from "@/stores/useAuthStore";
import { useChatStore } from "@/stores/useChatStore";

const updateApiToken = (token: string | null) => {
  if (token) {
    axiosInstance.defaults.headers.common["Authorization"] =
      `Bearer ${token}`;
  } else {
    delete axiosInstance.defaults.headers.common["Authorization"];
  }
};

const AuthProvider = ({ children }: { children: React.ReactNode }) => {
  const { getToken, userId, isLoaded } = useAuth();

  const [loading, setLoading] = useState(true);

  const { checkAdminStatus } = useAuthStore();
  const { initSocket, disconnectSocket } = useChatStore();

  useEffect(() => {
    if (!isLoaded) return;

    let cancelled = false;

    const initAuth = async () => {
      try {
        const token = await getToken();

        if (cancelled) return;

        updateApiToken(token);

        if (token && userId) {
          await checkAdminStatus();

          if (!cancelled) {
            initSocket(userId);
          }
        }
      } catch (error) {
        if (!cancelled) {
          updateApiToken(null);
          console.error("Error in Auth Provider:", error);
        }
      } finally {
        if (!cancelled) {
          setLoading(false);
        }
      }
    };

    initAuth();

    return () => {
      cancelled = true;
      disconnectSocket();
    };
  }, [
    isLoaded,
    getToken,
    userId,
    checkAdminStatus,
    initSocket,
    disconnectSocket,
  ]);

  if (loading || !isLoaded) {
    return (
      <div className="h-screen w-full flex items-center justify-center">
        <Loader className="size-8 text-emerald-500 animate-spin" />
      </div>
    );
  }

  return <>{children}</>;
};

export default AuthProvider;
