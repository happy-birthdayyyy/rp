FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY server ./server
COPY shared ./shared
COPY public ./public
RUN mkdir data && chown node data
USER node
EXPOSE 3000
CMD ["node", "server/index.js"]
