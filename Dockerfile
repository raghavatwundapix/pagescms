FROM node:22-slim AS lib
WORKDIR /lib
RUN corepack enable
COPY . .
RUN pnpm install --frozen-lockfile && pnpm pack --pack-destination /pkg

FROM node:22-slim AS build
COPY --from=lib /pkg /pkg
COPY --from=lib /lib/packages/create-pagescms /create
RUN node /create/cli.mjs /app --target node
WORKDIR /app
RUN rm -f .env.local \
 && npm pkg set dependencies.pagescms="file:$(ls /pkg/pagescms-*.tgz)" \
 && npm install --no-audit --no-fund \
 && npm run build

FROM node:22-slim
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app ./
RUN mkdir -p /var/lib/pagescms
EXPOSE 3000
CMD ["sh", "-c", "npm run migrate && npm start -- --host 0.0.0.0 --port 3000"]
