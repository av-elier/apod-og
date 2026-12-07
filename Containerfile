FROM docker.io/library/rust:1.94-bookworm AS builder

WORKDIR /usr/src/apod-og

RUN apt-get update && \
    apt-get install -y --no-install-recommends pkg-config libssl-dev && \
    rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock ./
RUN mkdir -p src && \
    printf 'fn main() {}\n' > src/main.rs && \
    cargo build --release --locked && \
    rm -rf src target/release/apod-og* target/release/deps/apod_og*

COPY src ./src
RUN cargo build --release --locked

FROM docker.io/library/debian:bookworm-slim

RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates libssl3 && \
    rm -rf /var/lib/apt/lists/* && \
    groupadd --gid 10001 appuser && \
    useradd --no-create-home --uid 10001 --gid 10001 --shell /usr/sbin/nologin appuser

WORKDIR /app
COPY --from=builder --chown=root:root --chmod=0755 /usr/src/apod-og/target/release/apod-og /app/apod-og

USER 10001:10001

ENV PORT=8080
EXPOSE 8080

CMD ["/app/apod-og"]
