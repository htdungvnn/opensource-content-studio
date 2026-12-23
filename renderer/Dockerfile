FROM node:22-bookworm-slim

WORKDIR /app

RUN apt-get update && apt-get install -y \
    libnss3 \
    libdbus-1-3 \
    libatk1.0-0 \
    libgbm1 \
    libasound2 \
    libxrandr2 \
    libxkbcommon0 \
    libxfixes3 \
    libxcomposite1 \
    libxdamage1 \
    libatk-bridge2.0-0 \
    libpango-1.0-0 \
    libcairo2 \
    libcups2 \
    fonts-noto-core \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY package.json ./

RUN npm install

RUN npx remotion browser ensure

COPY tsconfig.json ./
COPY src ./src
COPY render.mjs ./

RUN mkdir -p /app/input /app/output

CMD ["npm", "run", "render"]