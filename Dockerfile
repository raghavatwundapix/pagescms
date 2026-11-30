FROM node:22-slim AS build
WORKDIR /src
RUN npx -y create-pagescms@latest app --target node
WORKDIR /src/app
RUN rm -f .env.local && npm install --no-audit --no-fund && npm run build

FROM node:22-slim
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /src/app ./
RUN mkdir -p /var/lib/pagescms
EXPOSE 3000
CMD ["sh", "-c", "npm run migrate && npm start -- --host 0.0.0.0 --port 3000"]
