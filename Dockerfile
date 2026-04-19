# ── Stage 1: install backend dependencies ────────────────────────────────────
FROM node:20-alpine AS backend-deps
WORKDIR /app/backend
COPY backend/package*.json ./
RUN npm ci --omit=dev

# ── Stage 2: install frontend dependencies ───────────────────────────────────
FROM node:20-alpine AS frontend-deps
WORKDIR /app/frontend
COPY frontend/package*.json ./
RUN npm ci

# ── Stage 3: final runtime image ─────────────────────────────────────────────
FROM node:20-alpine

WORKDIR /app

# Copy backend source + production node_modules
COPY --from=backend-deps /app/backend/node_modules ./backend/node_modules
COPY backend/ ./backend/

# Copy frontend source + node_modules (http-server lives here)
COPY --from=frontend-deps /app/frontend/node_modules ./frontend/node_modules
COPY frontend/ ./frontend/

# Copy the startup script and make it executable
COPY start.sh ./start.sh
RUN chmod +x ./start.sh

# Backend listens on $PORT (set by Railway); frontend on 3000
EXPOSE 5000
EXPOSE 3000

CMD ["sh", "start.sh"]
