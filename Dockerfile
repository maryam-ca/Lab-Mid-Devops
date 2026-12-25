FROM node:22-alpine
WORKDIR /app
COPY package.json ./
COPY public ./public
COPY src ./src
COPY scripts ./scripts
COPY test ./test
ENV DATA_DIR=/data
ENV PORT=3000
RUN mkdir -p /data && chown -R node:node /app /data
USER node
EXPOSE 3000
CMD ["node", "src/server.js"]