import { useSearchParams } from "react-router-dom";

interface LoginError {
  title: string;
  description: string;
}

const DEFAULT_ERROR: LoginError = {
  title: "Login Failed",
  description:
    "Something went wrong while logging in with Discord. Please try again in a few minutes.",
};

// Keys are error codes from social-auth
const ERRORS = new Map<string | null, LoginError>([
  [
    "authentication_disallowed",
    {
      title: "Access Denied",
      description:
        "The archive is only open to members of our Discord server. If you are a member, check that you are logged in to Discord with the right account, then try again.",
    },
  ],
  [
    "authorization_declined",
    {
      title: "Login Canceled",
      description:
        "The archive needs permission from Discord to confirm that you are a member of our server.",
    },
  ],
]);

/**
 * Shown when a Discord login fails.
 * This view must stay outside of AuthRequired.
 */
export default function LoginErrorView(): React.JSX.Element {
  const [searchParams] = useSearchParams();
  const { title, description } =
    ERRORS.get(searchParams.get("error_code")) ?? DEFAULT_ERROR;

  return (
    <main className="mx-auto flex min-h-dvh max-w-xl flex-col items-center justify-center px-4 py-10 text-center">
      <img src="/static/images/ufp.webp" alt="" className="w-40" />
      <h1 className="font-title text-lcarsYellow-200 pt-8 text-3xl tracking-wide">
        {title}
      </h1>
      <p className="pt-4 leading-loose">{description}</p>
      {/* Loading the home page starts a new login */}
      <a
        href="/"
        className="bg-lcarsBlue-600 hover:bg-lcarsPurple-100 mt-8 rounded-md px-4 py-2 text-sm"
      >
        Try again
      </a>
    </main>
  );
}
