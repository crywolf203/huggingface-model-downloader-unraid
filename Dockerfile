# syntax=docker/dockerfile:1

ARG UPSTREAM_IMAGE=ghcr.io/bodaay/huggingfacemodeldownloader:latest
FROM ${UPSTREAM_IMAGE}

ARG UPSTREAM_DIGEST=unknown

USER root

RUN apk add --no-cache su-exec

COPY docker-entrypoint.sh /usr/local/bin/unraid-entrypoint

RUN chmod 0755 /usr/local/bin/unraid-entrypoint

ENV HF_HOME=/home/hfdownloader/.cache/huggingface \
    EXPORT_DIR=/exports \
    FIX_PERMISSIONS=false \
    HOME=/home/hfdownloader

LABEL org.opencontainers.image.title="HuggingFace Model Downloader for Unraid" \
      org.opencontainers.image.description="Thin Unraid permissions wrapper around the upstream HuggingFace Model Downloader" \
      org.opencontainers.image.source="https://github.com/crywolf203/huggingface-model-downloader-unraid" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.base.name="ghcr.io/bodaay/huggingfacemodeldownloader:latest" \
      org.opencontainers.image.base.digest="${UPSTREAM_DIGEST}"

ENTRYPOINT ["/usr/local/bin/unraid-entrypoint"]
CMD ["serve", "--export-dir=/exports"]
