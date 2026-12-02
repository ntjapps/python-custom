# Base pinned by digest (multi-arch index): `docker buildx imagetools inspect python:3-slim`, copy the top-level "Digest:".
# Dependabot (docker, target dev) opens a PR when the digest moves.
FROM python:3-slim@sha256:08a4c22c92b79ec821a7ad49768480039ee5b7accac3955228e75366e30abc8e

ARG ORACLE_VERSION=21.24.0.0.0
ARG ORACLE_SIMPLE_VERSION=2124000
ARG ORACLE_ZIP_DIR=instantclient_21_24
# Instant Client 21 has no Linux arm64 build; arm64 images get 19.x, the
# newest line Oracle ships for aarch64. /usr/oracle/instantclient points at
# whichever one was installed.
ARG ORACLE_ARM64_VERSION=19.33.0.0.0
ARG ORACLE_ARM64_SIMPLE_VERSION=1933000
ARG ORACLE_ARM64_ZIP_DIR=instantclient_19_33
# SHA-256 of the four zips above (computed from the files download.oracle.com served on 2026-11-12, i.e. trust on first download:
# compare with Oracle's download page when bumping). The build fails on a mismatch. Bump a version and its two hashes together, per arch.
ARG ORACLE_BASIC_SHA256=e384447b08e8242b80b3f225703312e66c8fd522e1450c93f774b9545744d87e
ARG ORACLE_SDK_SHA256=47224bbdc42c120528079a08e5463f3b9ab53d6dfa2626ab01fde309969ff44a
ARG ORACLE_ARM64_BASIC_SHA256=38d2151b5201630f1eb357a75f3f62e20b4de8407ec2e95d9c9a7be4257ce056
ARG ORACLE_ARM64_SDK_SHA256=1a54db2d04da848d130cb6e6c2a56d6f79638838b44bddf3adc43fc364b7b0a8
ARG TARGETARCH

# Update, install dependencies, download and install Oracle Instant Client in one RUN
RUN apt-get update && \
    apt-get install -y --no-install-recommends ca-certificates curl unzip libaio-dev && \
    mkdir -p /usr/oracle && \
    case "${TARGETARCH:-amd64}" in \
        arm64) ic_arch=arm64; ic_ver=${ORACLE_ARM64_VERSION}; ic_simple=${ORACLE_ARM64_SIMPLE_VERSION}; ic_dir=${ORACLE_ARM64_ZIP_DIR}; ic_basic_sha=${ORACLE_ARM64_BASIC_SHA256}; ic_sdk_sha=${ORACLE_ARM64_SDK_SHA256} ;; \
        *) ic_arch=x64; ic_ver=${ORACLE_VERSION}; ic_simple=${ORACLE_SIMPLE_VERSION}; ic_dir=${ORACLE_ZIP_DIR}; ic_basic_sha=${ORACLE_BASIC_SHA256}; ic_sdk_sha=${ORACLE_SDK_SHA256} ;; \
    esac && \
    curl -fsSL "https://download.oracle.com/otn_software/linux/instantclient/${ic_simple}/instantclient-basic-linux.${ic_arch}-${ic_ver}dbru.zip" -o /usr/oracle/oic.zip && \
    curl -fsSL "https://download.oracle.com/otn_software/linux/instantclient/${ic_simple}/instantclient-sdk-linux.${ic_arch}-${ic_ver}dbru.zip" -o /usr/oracle/sdk.zip && \
    echo "${ic_basic_sha}  /usr/oracle/oic.zip" | sha256sum -c - && \
    echo "${ic_sdk_sha}  /usr/oracle/sdk.zip" | sha256sum -c - && \
    cd /usr/oracle && \
    unzip -qo oic.zip && \
    unzip -qo sdk.zip && \
    ln -sfn /usr/oracle/${ic_dir} /usr/oracle/instantclient && \
    rm -f oic.zip sdk.zip && \
    echo /usr/oracle/instantclient > /etc/ld.so.conf.d/oracle-instantclient.conf && \
    # Debian 13 ships only libaio.so.1t64; Instant Client links against libaio.so.1.
    for aio in /usr/lib/*/libaio.so.1t64; do \
        [ -e "$(dirname "$aio")/libaio.so.1" ] || ln -s "$aio" "$(dirname "$aio")/libaio.so.1"; \
    done && \
    ldconfig && \
    ! ldd /usr/oracle/instantclient/libclntsh.so | grep 'not found' && \
    apt-get purge -y --auto-remove curl unzip && \
    rm -rf /var/lib/apt/lists/*
