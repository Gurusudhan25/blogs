# Build stage
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./
COPY tsconfig*.json ./
COPY angular.json ./

# Install dependencies
RUN npm i

# Copy source code
COPY src ./src
COPY public ./public

# Build the Angular application
RUN npm run build

# Production stage
FROM node:20-alpine

WORKDIR /app

# Install a simple HTTP server to serve the built application
RUN npm install -g http-server

# Copy built application from builder stage
COPY --from=builder /app/dist/blogs/browser ./

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
  CMD wget --quiet --tries=1 --spider http://localhost:80/ || exit 1

# Start the HTTP server
CMD ["http-server", ".", "-p", "80", "-c-1", "-g"]
