FROM docker.io/library/node:24-bookworm@sha256:2eff7bfe375e165896a9398f15ec98647a1882909c9fb31fca16dd3e1dfe3624 AS build
COPY --from=docker.io/oven/bun:1.3.14@sha256:e10577f0db68676a7024391c6e5cb4b879ebd17188ab750cf10024a6d700e5c4 /usr/local/bin/bun /usr/local/bin/bun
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
