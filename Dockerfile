# Production image

# ── Stage 1: build the frontend ─────────────────────────────
FROM node:lts AS frontend-builder
WORKDIR /app
COPY frontend/package*.json ./
RUN set -eux; npm ci
COPY frontend/ ./
RUN set -eux; npm run build

# ── Stage 2: build the backend ─────────────────────────────
FROM python:3.13-slim AS app
LABEL org.opencontainers.image.title="Phoenix Archive (datarod)"
LABEL org.opencontainers.image.description="Phoenix Archive production image"
LABEL org.opencontainers.image.authors="Winston Astrachan"

# Build dependencies for mysqlclient
RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
    build-essential \
    default-libmysqlclient-dev \
    pkg-config; \
    rm -rf /var/lib/apt/lists/*

# Copy uv from the official image
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

ENV PYTHONUNBUFFERED=1 \
    UV_PROJECT_ENVIRONMENT=/opt/venv \
    UV_COMPILE_BYTECODE=1 \
    UV_LINK_MODE=copy \
    UV_NO_DEV=1 \
    PATH="/opt/venv/bin:$PATH"

WORKDIR /app

# Install python dependencies
COPY backend/pyproject.toml backend/uv.lock ./
RUN set -eux; uv sync --frozen --no-install-project

# Include backend source and frontend from build stage 1
COPY backend/ ./
COPY --from=frontend-builder /backend/spa ./spa
RUN set -eux; python manage.py collectstatic --noinput

EXPOSE 8000
CMD ["gunicorn", "datarod.wsgi:application", "--bind", "0.0.0.0:8000"]
