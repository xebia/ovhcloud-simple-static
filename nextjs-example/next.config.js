/** @type {import('next').NextConfig} */
const nextConfig = {
  // For static export (recommended for hobby projects)
  // Uncomment the line below if you want static export
  // output: 'export',

  // For server-side rendering (if you need API routes)
  // Keep the output line commented out

  // Optimize images for static export
  images: {
    unoptimized: true, // Required for static export
  },

  // Disable server-side features for static export
  trailingSlash: true,

  // Environment variables
  env: {
    CUSTOM_KEY: process.env.CUSTOM_KEY,
  },

  // Headers for security
  async headers() {
    return [
      {
        source: "/(.*)",
        headers: [
          {
            key: "X-Frame-Options",
            value: "SAMEORIGIN",
          },
          {
            key: "X-Content-Type-Options",
            value: "nosniff",
          },
          {
            key: "Referrer-Policy",
            value: "origin-when-cross-origin",
          },
        ],
      },
    ];
  },

  // Redirects (if needed)
  async redirects() {
    return [
      // Example redirect
      // {
      //   source: '/old-page',
      //   destination: '/new-page',
      //   permanent: true,
      // },
    ];
  },

  // Rewrites (if needed)
  async rewrites() {
    return [
      // Example rewrite
      // {
      //   source: '/api/:path*',
      //   destination: 'http://localhost:3001/api/:path*',
      // },
    ];
  },
};

module.exports = nextConfig;
