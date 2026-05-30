# syntax=docker/dockerfile:1
FROM swift:6.3-noble AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends sqlite3 libsqlite3-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

COPY Package.swift Package.resolved ./
RUN swift package resolve

# Copy the rest of the source code
COPY . .

# 1. Build the application (Check logs here if it fails!)
RUN swift build -c release --static-swift-stdlib

# 2. Stage the binary
RUN mkdir -p /app \
    && cp .build/release/HummingSwift /app/HummingSwift

FROM swift:6.3-noble-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl sqlite3 \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /root/Documents

WORKDIR /app

COPY --from=build /app/HummingSwift ./HummingSwift

EXPOSE 8000

CMD ["/app/HummingSwift"]
