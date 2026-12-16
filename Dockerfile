# Build Mousr for the platform selected by Docker Buildx.

FROM rust:1-bookworm AS build

ARG VERSION
ARG GIT_SHA=unknown
ENV MOUSR_GIT_SHA="${GIT_SHA}"
WORKDIR /build

RUN apt-get update \
    && apt-get install --no-install-recommends -y \
       libwayland-dev \
       libxkbcommon-dev \
       pkg-config \
    && rm -rf /var/lib/apt/lists/*

COPY Cargo.toml Cargo.lock build.rs ./
COPY src ./src
COPY assets ./assets
COPY VERSION ./VERSION

RUN cargo build --release --locked \
    && install -Dm755 target/release/mousr /build/mousr

FROM scratch AS downloads
COPY --from=build /build/mousr /mousr
