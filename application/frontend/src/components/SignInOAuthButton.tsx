
import { useSignIn } from "@clerk/react";
import { Button } from "./ui/button";

const SignInOAuthButton = () => {
  const { signIn, fetchStatus } = useSignIn();

  const signInWithGoogle = async () => {
    const { error } = await signIn.sso({
      strategy: "oauth_google",
      redirectCallbackUrl: "/sso-callback",
      redirectUrl: "/auth-callback",
    });

    if (error) {
      console.error("Google sign-in failed:", error);
    }
  };

  return (
    <Button
      variant="secondary"
      onClick={signInWithGoogle}
      disabled={fetchStatus === "fetching"}
      className="w-full text-white border-zinc-200 h-11"
    >
      Continue with Google
    </Button>
  );
};

export default SignInOAuthButton;
