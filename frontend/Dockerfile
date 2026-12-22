# Frontend development image
FROM node:lts AS dev

LABEL org.opencontainers.image.title="Phoenix Archive (datarod)"
LABEL org.opencontainers.image.description="Phoenix Archive frontend dev server"
LABEL org.opencontainers.image.authors="Winston Astrachan"

WORKDIR /app
COPY package*.json ./
RUN set -eux; npm ci
COPY . .

EXPOSE 8080
CMD ["npm", "run", "dev"]
