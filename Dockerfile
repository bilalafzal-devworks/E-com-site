FROM node:20.18.1-alpine3.20

# Upgrade base Alpine packages to patch OS-level CVEs flagged by Trivy
RUN apk update && apk upgrade --no-cache

WORKDIR /app

# Copy lockfile first so npm ci layer caches cleanly and satisfies Hadolint
COPY package*.json ./

# Install production dependencies deterministically and clean npm cache
RUN npm ci --omit=dev && npm cache clean --force

# Copy remaining application source code
COPY . .

# Run as non-root built-in node user for container security
USER node

EXPOSE 3000

CMD ["node", "server.js"]
