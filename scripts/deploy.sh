#!/bin/bash
set -euo pipefail

APP_DIR="$HOME/student-management-system"
IMAGE_NAME="student-management:1.0"
CONTAINER_NAME="student-app"

if [ ! -d "$APP_DIR" ]; then
  echo "ERROR: Application directory $APP_DIR not found."
  exit 1
fi

cd "$APP_DIR"
echo "Pulling latest changes from GitHub..."
git pull origin main

echo "Building Docker image $IMAGE_NAME..."
docker build -t "$IMAGE_NAME" -f docker/Dockerfile .

echo "Stopping and removing old container (if any)..."
docker stop "$CONTAINER_NAME" 2>/dev/null || true
docker rm "$CONTAINER_NAME" 2>/dev/null || true

mkdir -p "$APP_DIR/app/data"
echo "Starting container $CONTAINER_NAME on port 80 -> 5000..."
docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  -p 80:5000 \
  -v "$APP_DIR/app/data:/app/data" \
  "$IMAGE_NAME"

echo "SUCCESS: Deployment completed!"
docker ps --filter "name=$CONTAINER_NAME"
