# Monolith: Vite frontend + Express API. Build from repo root

# --- Stage 1: Build the SPA (Vite) ---
# Produces static HTML/JS/CSS under dist/ - copied into the final image as ./public. 
FROM node:24-bookworm-slim AS frontend-build
WORKDIR /app/frontend
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
# Empty = the browser calls the API on the same domain
ENV VITE_API_URL=
ARG VITE_CLERK_PUBLISHABLE_KEY
ENV VITE_CLERK_PUBLISHABLE_KEY=$VITE_CLERK_PUBLISHABLE_KEY
RUN npm run build

# --- Stage 2: Compile the API (TypeScript -> JavaScript) --- 
# Produces dist/ with index,js and the rest of the server bundle
FROM node:24-bookworm-slim AS backend-build
WORKDIR /app
COPY backend/package.json backend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY backend/ ./
RUN npm run build

# --- Stage 3: Runtime image (only prod deps + built assets) ---
# Express serves API routes and static files from public/ (the Vite build from stage 1). 
FROM node:24-bookworm-slim AS runner
WORKDIR /app
ENV NODE_ENV=production
COPY backend/package.json backend/package-lock.json ./
RUN npm ci --omit=dev --no-audit --no-fund && npm cache clean --force
COPY --from=backend-build /app/dist ./dist
COPY --from=frontend-build /app/frontend/dist ./public
EXPOSE 3001
USER node
CMD ["node", "dist/index.js"]