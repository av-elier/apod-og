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
    useradd --system --user-group --no-create-home --uid 10001 --shell /usr/sbin/nologin appuser

WORKDIR /app
COPY --from=builder /usr/src/apod-og/target/release/apod-og /app/apod-og

USER appuser

ENV PORT=8080
EXPOSE 8080

CMD ["/app/apod-og"]
