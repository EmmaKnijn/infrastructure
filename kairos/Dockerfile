ARG KAIROS_BASE_IMAGE=quay.io/kairos/alpine:3.21-core-amd64-generic-v3.7.2
FROM ${KAIROS_BASE_IMAGE}

# Install Docker, Docker Compose, NetBird, and basic operational utilities
RUN apk add --no-cache \
      docker \
      docker-cli-compose \
      docker-openrc \
      netbird \
      netbird-openrc \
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
