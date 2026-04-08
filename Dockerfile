FROM ubuntu:24.04

# Set environment variables
ENV DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8
ENV TZ=UTC

USER root

RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        git \
        build-essential \
        pkg-config \
        libssl-dev \
        cmake \
        python3 \
        python3-pip \
        python3-venv \
        wget \
        ca-certificates \
        xz-utils \
        unzip \
        vim \
        nano \
        ripgrep \
        sudo && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Install Node.js via NodeSource (LTS)
RUN curl -fsSL https://deb.nodesource.com/setup_lts.x | bash - && \
    apt-get install -y nodejs && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Enable corepack and install yarn + pnpm
RUN corepack enable && \
    corepack prepare pnpm@latest --activate && \
    corepack prepare yarn@stable --activate

# Switch to ubuntu user for all userspace tooling
USER ubuntu

ENV PATH="/home/ubuntu/.local/bin:/home/ubuntu/.cargo/bin:${PATH}"

# Install Rust
RUN curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

# Install GitHub Copilot CLI via the official install script (installs to ~/.local/bin)
RUN curl -fsSL https://gh.io/copilot-install | bash

RUN mkdir -p /home/ubuntu/workspace

WORKDIR /home/ubuntu/workspace

# Login is done manually after the container starts:
#   github-copilot-cli auth login
CMD ["/bin/bash"]