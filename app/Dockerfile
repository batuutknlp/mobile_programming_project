# Stage 1: Flutter Web build
FROM debian:bookworm-slim AS builder

ARG FLUTTER_REF=3.50.0

ENV DEBIAN_FRONTEND=noninteractive \
    CI=true \
    PATH="/usr/local/flutter/bin:/usr/local/flutter/bin/cache/dart-sdk/bin:${PATH}"

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        git \
        libglu1-mesa \
        unzip \
        xz-utils \
        zip \
    && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch "${FLUTTER_REF}" https://github.com/flutter/flutter.git /usr/local/flutter \
    && git config --global --add safe.directory /usr/local/flutter \
    && flutter config --enable-web \
    && flutter precache --web

WORKDIR /app

COPY pubspec.* ./
RUN flutter pub get

COPY . .
RUN flutter build web --release

# Stage 2: Lightweight Nginx runtime
FROM nginx:stable-alpine

RUN rm -rf /usr/share/nginx/html/*
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/build/web /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
