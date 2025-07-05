import Image from "next/image";
import Link from "next/link";

export default function About() {
  return (
    <div className="flex flex-col items-center justify-center min-h-screen p-8">
      <Image
        src="/ovhcloud.svg"
        alt="OVHcloud logo"
        width={120}
        height={48}
        priority
      />
      <h1 className="text-2xl font-bold mt-6 mb-2">About This Project</h1>
      <p className="text-lg text-center max-w-xl mb-4">
        This is a demo Next.js app deployed on OVHcloud. The About page
        demonstrates static routing and asset usage.
      </p>
      <Link
        href="/"
        className="px-4 py-2 rounded bg-blue-700 text-white hover:bg-blue-800 transition"
      >
        Back to Home
      </Link>
    </div>
  );
}
