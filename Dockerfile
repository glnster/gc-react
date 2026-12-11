FROM node:26-alpine AS dev

# Lets a scaffold tool bind-mount the repo here for live reload
LABEL mp.dev-mount=/app

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci

# Copy source code
COPY . .

# Vite dev server (always listens on 5173)
EXPOSE 5173

# Start dev server
CMD ["npm", "run", "dev"]
