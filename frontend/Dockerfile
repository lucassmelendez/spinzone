FROM node:22-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
# NEXT_PUBLIC_* values are inlined into the browser bundle at build time.
ARG NEXT_PUBLIC_API_URL
ARG NEXT_PUBLIC_FASTAPI_URL
# Private addresses of the backends, used by the /api and /gestion proxy.
ARG INTERNAL_API_URL
ARG INTERNAL_GESTION_API_URL
ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL \
    NEXT_PUBLIC_FASTAPI_URL=$NEXT_PUBLIC_FASTAPI_URL \
    INTERNAL_API_URL=$INTERNAL_API_URL \
    INTERNAL_GESTION_API_URL=$INTERNAL_GESTION_API_URL
RUN npm run build

FROM node:22-alpine
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev
COPY --from=build /app/.next ./.next
COPY --from=build /app/public ./public
COPY --from=build /app/next.config.mjs ./
EXPOSE 4322
USER node
CMD ["npx", "next", "start", "-H", "0.0.0.0", "-p", "4322"]
