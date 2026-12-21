ARG BUN_IMAGE=oven/bun:1

FROM ${BUN_IMAGE} AS builder

WORKDIR /usr/src/app

COPY allcodex-portal/package.json allcodex-portal/bun.lock ./
RUN bun install --frozen-lockfile

COPY allcodex-portal ./
RUN bun run build

FROM ${BUN_IMAGE}

WORKDIR /usr/src/app

COPY --from=builder /usr/src/app/package.json ./
COPY --from=builder /usr/src/app/node_modules ./node_modules
COPY --from=builder /usr/src/app/.next ./.next
COPY --from=builder /usr/src/app/public ./public
COPY --from=builder /usr/src/app/next.config.ts ./
COPY --from=builder /usr/src/app/server.ts ./
COPY --from=builder /usr/src/app/lib/client-ip.ts ./lib/client-ip.ts

EXPOSE 3000
CMD [ "bun", "run", "start" ]
