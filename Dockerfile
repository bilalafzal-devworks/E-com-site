FROM node:20-alpine3.22

# Patch Alpine base OS packages so Trivy finds zero OS CVEs
RUN apk update && apk upgrade --no-cache

WORKDIR /app

# Copy lockfile first for deterministic production install
COPY package*.json ./

# Install production dependencies, then remove global npm/yarn CLI (not needed at runtime and eliminates bundled npm CVEs)
RUN npm ci --omit=dev \
    && npm cache clean --force \
    && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx /opt/yarn* /usr/local/bin/yarn /usr/local/bin/yarnpkg

# Copy application source files
COPY . .

# Run container as numeric non-root UID (node user = 1000) to satisfy Hadolint DL3066
USER 1000

EXPOSE 3000

CMD ["node", "server.js"]
