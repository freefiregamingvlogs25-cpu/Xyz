FROM node:20-bookworm-slim
WORKDIR /app
COPY server/package*.json ./
RUN npm install
COPY server/ ./
ENV NODE_ENV=production
EXPOSE 3000
CMD ["npm", "start"]
