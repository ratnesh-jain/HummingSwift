# HummingSwift Deployment (Mac Build -> Raspberry Pi Run)

`HummingSwift` is a Hummingbird Swift server app using `SQLiteData` for SQLite database operations.

This project is deployed with Docker using `Dockerfile` and `docker-compose.yml`.

Important: the Docker image is built on the Mac only. The Raspberry Pi does not compile Swift and does not build the image in this demo.

## Architecture

- App framework: Hummingbird
- Database layer: SQLiteData (SQLite file persisted in `/root/Documents` inside the container)
- Server port: `8000`
- Docker image name: `hummingswift-app:latest`

## Prerequisites

- Mac machine with Docker (Buildx enabled)
- Raspberry Pi with Docker
- SSH/SCP access to Raspberry Pi

## 1. Build image on Mac (only)

From project root (`HummingSwift`):

```bash
docker buildx build \
  --platform linux/arm64 \
  -t hummingswift-app:latest \
  --load \
  .
```

You can also build with Docker Compose on Mac:

```bash
docker compose build app
```

## 2. Save image to tar on Mac

```bash
docker save -o hummingswift-app.tar hummingswift-app:latest
```

## 3. Copy image tar and Compose file to Raspberry Pi

```bash
scp hummingswift-app.tar docker-compose.yml PI_USER@PI_HOST:~/
```

Also copy the docker-compose file to pi:

```bash
scp hummingswift-app.tar docker-compose.yml PI_USER@PI_HOST:~/
```

## 4. Load image on Raspberry Pi

```bash
ssh PI_USER@PI_HOST
docker load -i ~/hummingswift-app.tar
```

## 5. Run container on Raspberry Pi

Using Docker Compose (recommended):

```bash
cd ~
docker compose up -d
```

Equivalent direct `docker run` command:

```bash
docker run -d \
  --name hummingswift-app \
  --restart unless-stopped \
  -p 8000:8000 \
  -v hummingswift-sqlite-data:/root/Documents \
  hummingswift-app:latest
```

## 6. Verify on Raspberry Pi

```bash
docker ps
curl -i http://localhost:8000/health
```

Expected: HTTP `200` from `/health`.
