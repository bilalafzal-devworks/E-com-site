FROM node:20.18.1-alpine3.20

# Patch Alpine base OS packages so Trivy finds zero unpatched OS CVEs
RUN apk update && apk upgrade --no-cache

WORKDIR /app

# Copy lockfile first for deterministic npm ci install
COPY package*.json ./

RUN npm ci --omit=dev && npm cache clean --force

# Copy application source files
COPY . .

# Run container as numeric non-root UID (node user = 1000) to satisfy Hadolint DL3066
USER 1000

EXPOSE 3000

CMD ["node", "server.js"]
