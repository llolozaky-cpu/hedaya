#!/bin/sh
set -e

echo "Starting Hedaya Platform..."

# Start the backend in the background
echo "Starting backend server..."
node backend/server.js &
BACKEND_PID=$!

# Start the frontend http-server in the foreground (keeps container alive)
echo "Starting frontend server on port 3000..."
cd frontend && npx http-server -p 3000 -c-1 &
FRONTEND_PID=$!

echo "Backend PID: $BACKEND_PID"
echo "Frontend PID: $FRONTEND_PID"

# Wait for either process to exit
wait -n 2>/dev/null || wait
