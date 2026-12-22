FROM docker.io/oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 AS build
WORKDIR /build
COPY . .
RUN bun install --frozen-lockfile && bun run build
WORKDIR /build/apps/dashboard
RUN bun install --frozen-lockfile && bun run build && rm -rf node_modules /build/node_modules

FROM docker.io/library/caddy:2@sha256:ba5419d52b77fc3e52d78418342ed27f009d9d36dbae790d12a5dfbbde1b4ab7
ARG SOURCE_COMMIT=unknown
LABEL org.opencontainers.image.source="https://github.com/SnowballSH/foundationui"
LABEL org.opencontainers.image.revision="${SOURCE_COMMIT}"
RUN setcap -r /usr/bin/caddy
COPY Caddyfile.container /etc/caddy/Caddyfile
COPY --from=build /build/apps/dashboard/dist /srv
EXPOSE 8080
