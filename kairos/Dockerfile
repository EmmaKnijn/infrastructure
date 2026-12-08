ARG KAIROS_BASE_IMAGE=quay.io/kairos/alpine:3.21-core-amd64-generic-v3.7.2
FROM ${KAIROS_BASE_IMAGE}

# Enable Alpine community + pinned edge/community repo (for netbird)
RUN grep -q '/v3.21/community' /etc/apk/repositories || \
      echo 'https://dl-cdn.alpinelinux.org/alpine/v3.21/community' >> /etc/apk/repositories \
    && grep -q '@edge-community' /etc/apk/repositories || \
      echo '@edge-community https://dl-cdn.alpinelinux.org/alpine/edge/community' >> /etc/apk/repositories

# Install Docker, Docker Compose, NetBird, and basic operational utilities
RUN apk add --no-cache \
      docker \
      docker-cli-compose \
      docker-openrc \
      netbird@edge-community \
      netbird-openrc@edge-community \
      ca-certificates \
      curl \
      rsync \
      e2fsprogs \
      util-linux \
    && rc-update add docker default \
    && rc-update add netbird default

# Ensure Docker stores data on Kairos persistent partition (/usr/local is persistent on Kairos)
RUN mkdir -p /etc/docker && \
    printf '{\n  "data-root": "/usr/local/lib/docker",\n  "log-driver": "json-file",\n  "log-opts": {\n    "max-size": "10m",\n    "max-file": "3"\n  }\n}\n' > /etc/docker/daemon.json
