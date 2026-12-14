# Base pinned by digest (multi-arch index): `docker buildx imagetools inspect python:3-slim`, copy the top-level "Digest:".
# Dependabot (docker, target dev) opens a PR when the digest moves.
FROM python:3-slim@sha256:b70a7fb3e60ceaf202ec9643be7d05cfddd334840ec58c54cda64242d743e41d

# Update and install dependencies
RUN apt-get update && apt-get install -y curl && apt-get upgrade -y && \
    apt-get autoclean -y
