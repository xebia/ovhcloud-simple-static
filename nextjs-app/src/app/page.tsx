import Image from "next/image";

export default function Home() {
  return (
    <div className="flex flex-col items-center justify-center min-h-screen p-8 bg-gradient-to-br from-blue-50 to-blue-100 dark:from-blue-900 dark:to-blue-950">
      <div className="flex flex-col items-center gap-6">
        <Image
          src="/ovhcloud.svg"
          alt="OVHcloud logo"
          width={120}
          height={48}
          priority
        />
        <h1 className="text-3xl font-bold text-blue-900 dark:text-blue-100 text-center">
          There it is, our cloud experiment page!
        </h1>
        <p className="text-lg text-blue-800 dark:text-blue-200 text-center max-w-xl">
          This is a minimal Next.js app, ready for deployment on your OVHcloud
          infrastructure.
        </p>
      </div>
    </div>
  );
}
