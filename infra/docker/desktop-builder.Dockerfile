# syntax=docker/dockerfile:1
# Linux build environment for the Rust workspace. It runs format, check, lint,
# and unit tests headlessly. It cannot produce or run the Windows application;
# the Windows executable is built by the windows runner in the verify workflow.
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Taken from GPUI Kit's Ubuntu 24.04 install guide and trimmed to what a
# headless compile needs: no WebView, no speech, no GPU driver.
RUN --mount=type=cache,target=/var/cache/apt,sharing=locked \
    --mount=type=cache,target=/var/lib/apt,sharing=locked \
    rm -f /etc/apt/apt.conf.d/docker-clean \
 && apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git build-essential pkg-config cmake clang libclang-dev \
      libfontconfig-dev libwayland-dev libxkbcommon-x11-dev libx11-xcb-dev \
      libssl-dev libzstd-dev libvulkan1 \
 && mkdir -p /cargo-target /workspace \
 && chown ubuntu:ubuntu /cargo-target /workspace

# Non-root user from the base image (uid 1000).
USER ubuntu
ENV CARGO_HOME=/home/ubuntu/.cargo \
    RUSTUP_HOME=/home/ubuntu/.rustup \
    CARGO_TARGET_DIR=/cargo-target \
    PATH=/home/ubuntu/.cargo/bin:${PATH}

RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs \
      | sh -s -- -y --default-toolchain none --profile minimal \
 && mkdir -p "$CARGO_HOME/registry" "$CARGO_HOME/git"

# The repository's rust-toolchain.toml is the single source of the Rust version.
COPY --chown=ubuntu:ubuntu rust-toolchain.toml /tmp/toolchain/rust-toolchain.toml
RUN cd /tmp/toolchain && rustup toolchain install && rustup show active-toolchain && rm -rf /tmp/toolchain

WORKDIR /workspace
