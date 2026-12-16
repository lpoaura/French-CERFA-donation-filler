# Development Dockerfile for VSCode Dev Container
# Based on the production image but optimized for development
FROM python:3.12-slim-bookworm

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    PIP_NO_CACHE_DIR=1 \
    DEBIAN_FRONTEND=noninteractive

# Install development dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    # Development tools
    curl \
    git \
    build-essential \

    # Python development
    python3-dev \
    python3-venv \

    # Django dependencies
    gettext \
    libharfbuzz-subset0 \
    libharfbuzz0b \
    libopenjp2-7 \
    libpango-1.0-0 \
    libpangoft2-1.0-0 \
    libpq5 \

    # Debugging tools
    gdb \
    lldb \
    net-tools \
    iproute2 \
    procps \

    # VSCode requirements
    openssh-client \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Create development user (same UID as host for volume permissions)
ARG USERNAME=appuser
ARG USER_UID=1000
ARG USER_GID=1000

RUN groupadd --gid ${USER_GID} ${USERNAME} || true && \
    adduser --uid ${USER_UID} --gid ${USER_GID} --disabled-password --gecos "" ${USERNAME} && \
    echo "${USERNAME} ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers && \
    mkdir -p /app/media /app/staticfiles /app/staticfiles_admin /app/logs && \
    chown -R ${USERNAME}:${USERNAME} /app

WORKDIR /app

# Install Poetry
RUN curl -sSL https://install.python-poetry.org | python3 - --version 1.8.0
ENV PATH="/root/.local/bin:${PATH}"

# Copy requirements first to leverage Docker cache
COPY requirements.txt /tmp/requirements.txt
COPY pyproject.toml /tmp/pyproject.toml

# Install production requirements
RUN python -m pip install --no-cache-dir --upgrade pip && \
    python -m pip install --no-cache-dir -r /tmp/requirements.txt && \
    # Clean up
    rm -f /tmp/requirements.txt /tmp/pyproject.toml

# Install development tools globally (for easier access)
RUN python -m pip install --no-cache-dir \
    debugpy \
    ruff \
    pre-commit \

# Create virtual environment
RUN python -m venv /app/.venv

# Set up entrypoint
COPY docker-entrypoint.sh /app/docker-entrypoint.sh
RUN chmod +x /app/docker-entrypoint.sh

# Switch to the development user
USER ${USERNAME}
ENV PATH="/app/.venv/bin:${PATH}"

# Default command
CMD ["/bin/bash"]
