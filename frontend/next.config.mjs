/** @type {import('next').NextConfig} */
// When both are set (docker compose), the browser only talks to this server:
// /api -> Express and /gestion -> FastAPI are proxied over the private network,
// so the backends never need to be published.
const internalApi = process.env.INTERNAL_API_URL;
const internalGestionApi = process.env.INTERNAL_GESTION_API_URL;

const nextConfig = {
  reactStrictMode: true,
  // FastAPI redirects '/pedidos' <-> '/pedidos/'; let it answer instead of
  // Next normalizing the slash first (which would leak the internal host).
  skipTrailingSlashRedirect: true,
  async rewrites() {
    if (!internalApi || !internalGestionApi) return [];
    return [
      { source: '/api/:path*', destination: `${internalApi}/api/:path*` },
      { source: '/gestion/:path*', destination: `${internalGestionApi}/:path*` },
    ];
  },
  env: {
    NEXT_PUBLIC_API_URL: process.env.NEXT_PUBLIC_API_URL || 'https://sz-backend.vercel.app/api',
    NEXT_PUBLIC_FASTAPI_URL: process.env.NEXT_PUBLIC_FASTAPI_URL || 'https://szfast-api.vercel.app',
  },
  images: {
    domains: ['picsum.photos', 'images.unsplash.com'],
  },
  eslint: {
    ignoreDuringBuilds: true,
  },
  typescript: {
    ignoreBuildErrors: true,
  },
};

export default nextConfig; 