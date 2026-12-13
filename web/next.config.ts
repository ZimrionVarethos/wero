import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  outputFileTracingIncludes: { '/*': ['./certs/*.crt'] },
  poweredByHeader: false,
  async redirects() {
    return [{ source: '/app', destination: '/app/index.html', permanent: false }];
  },
  async headers() {
    return [{ source: '/:path*', headers: [
      { key: 'X-Content-Type-Options', value: 'nosniff' },
      { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
      { key: 'X-Frame-Options', value: 'SAMEORIGIN' },
    ] }, { source: '/api/:path*', headers: [
      { key: 'Cache-Control', value: 'no-store' },
      { key: 'Vary', value: 'Cookie, Authorization' },
    ] }, { source: '/app/:path*', headers: [
      { key: 'Cache-Control', value: 'no-cache, max-age=0, must-revalidate' },
    ] }, { source: '/api/mobile/video', headers: [
      { key: 'Cache-Control', value: 'public, max-age=60, s-maxage=300' },
      { key: 'Vary', value: 'Accept-Encoding' },
    ] }];
  },

  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
