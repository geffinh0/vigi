# Vigi Família (painel web) em um container: compila com o Flutter e serve com
# nginx. Rode a partir da raiz do repositório:
#   docker compose -f deploy/familia/docker-compose.yml up -d --build

# ── 1. Compila o painel ───────────────────────────────────────────────────
FROM ghcr.io/cirruslabs/flutter:3.38.5 AS build
WORKDIR /app

# Dependências antes do código, para o Docker reaproveitar o cache.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter build web -t lib/main_family.dart --release

# ── 2. Serve os arquivos estáticos ────────────────────────────────────────
FROM nginx:1.27-alpine
COPY deploy/familia/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=3s CMD wget -qO- http://127.0.0.1/healthz || exit 1
