import Link from "next/link";

const catImages = [
  {
    url: "https://cataas.com/cat?width=300&height=200&random=1",
    caption: "Sleepy Cat",
  },
  {
    url: "https://cataas.com/cat?width=300&height=250&random=2",
    caption: "Curious Cat",
  },
  {
    url: "https://cataas.com/cat?width=200&height=300&random=3",
    caption: "Playful Cat",
  },
  {
    url: "https://cataas.com/cat?width=250&height=200&random=4",
    caption: "Majestic Cat",
  },
  {
    url: "https://cataas.com/cat?width=220&height=220&random=5",
    caption: "Chill Cat",
  },
  {
    url: "https://cataas.com/cat?width=300&height=180&random=6",
    caption: "Zoomies Cat",
  },
  {
    url: "https://cataas.com/cat?width=180&height=300&random=7",
    caption: "Nap Time Cat",
  },
  {
    url: "https://cataas.com/cat?width=260&height=210&random=8",
    caption: "Hungry Cat",
  },
];

export default function Gallery() {
  return (
    <div className="flex flex-col items-center min-h-screen p-8">
      <img
        src="/catheader.jpg"
        alt="Cat Gallery Header"
        className="w-full max-w-3xl rounded-xl shadow-lg mb-8 object-cover"
        style={{ maxHeight: 320 }}
      />
      <h1 className="text-5xl font-extrabold mb-2 text-blue-900 dark:text-blue-100 text-center drop-shadow-lg">
        🐾 Cat Gallery
      </h1>
      <p className="mb-10 text-lg text-blue-800 dark:text-blue-200 text-center max-w-2xl">
        A purrfect wall of random cats, powered by{" "}
        <a
          href="https://cataas.com/"
          target="_blank"
          rel="noopener noreferrer"
          className="underline text-blue-700"
        >
          Cataas
        </a>
        !
      </p>
      <div className="columns-1 sm:columns-2 md:columns-3 gap-6 w-full max-w-5xl">
        {catImages.map((cat, idx) => (
          <div
            key={idx}
            className="mb-6 break-inside-avoid rounded-lg overflow-hidden shadow-lg bg-white dark:bg-blue-950"
          >
            {/* eslint-disable-next-line @next/next/no-img-element */}
            <img
              src={cat.url}
              alt={cat.caption}
              className="w-full object-cover"
              style={{ minHeight: 150, maxHeight: 320 }}
              loading="lazy"
            />
            <div className="p-3 text-center text-blue-900 dark:text-blue-100 text-base font-semibold">
              {cat.caption}
            </div>
          </div>
        ))}
      </div>
      <Link
        href="/"
        className="px-4 py-2 rounded bg-blue-700 text-white hover:bg-blue-800 transition mt-8"
      >
        Back to Home
      </Link>
    </div>
  );
}
