# HuggingFace Model Downloader for Unraid

[![Build](https://github.com/crywolf203/huggingface-model-downloader-unraid/actions/workflows/publish.yml/badge.svg)](https://github.com/crywolf203/huggingface-model-downloader-unraid/actions/workflows/publish.yml)
[![Container](https://img.shields.io/badge/GHCR-container-blue?logo=docker)](https://github.com/crywolf203/huggingface-model-downloader-unraid/pkgs/container/huggingface-model-downloader-unraid)
[![License](https://img.shields.io/github/license/crywolf203/huggingface-model-downloader-unraid)](LICENSE)
[![Upstream](https://img.shields.io/badge/upstream-HuggingFaceModelDownloader-yellow)](https://github.com/bodaay/HuggingFaceModelDownloader)

A tiny Unraid-friendly wrapper for the upstream [HuggingFace Model Downloader](https://github.com/bodaay/HuggingFaceModelDownloader).

## Explain it like I am five

The upstream downloader knows how to download AI models, but it does not always have permission to write into a brand-new Unraid folder.

This wrapper does three small things:

1. It makes sure the model folders exist.
2. It gives the upstream downloader permission to use those folders.
3. It steps out of the way and starts the real upstream application.

That is all. This is **not a fork** and it does not change the downloader.

## What is included?

- The original upstream application and WebUI.
- Automatic first-start folder permissions for Unraid.
- A persistent Hugging Face cache.
- A separate folder for plain-file exports.
- Automatic container builds when upstream changes.
- No database and no extra services.

## What can the application do?

- Analyze Hugging Face repositories before downloading.
- Select individual GGUF quantizations.
- Resume interrupted downloads.
- Download public, private and gated models.
- Browse the local model cache.
- Export cached models as ordinary files for llama.cpp, LM Studio, Ollama imports and network shares.

It downloads and organizes models. It does **not** run the model or provide a chat interface.

## Recommended Unraid installation

Install **HuggingFace Model Downloader** from Community Applications.

The Unraid template is maintained in:

[crywolf203/unraid-templates](https://github.com/crywolf203/unraid-templates)

Default locations:

| Purpose | Unraid path | Container path |
|---|---|---|
| Hugging Face cache | `/mnt/ai_models/huggingface` | `/home/hfdownloader/.cache/huggingface` |
| Plain-file exports | `/mnt/ai_models/exports` | `/exports` |
| WebUI | Host port `18080` | Container port `8080` |

Open:

```text
http://YOUR-UNRAID-IP:18080
```

## First download

1. Open the WebUI.
2. Select **Analyze**.
3. Enter a repository ID such as `owner/model-GGUF`.
4. Review the available files.
5. Select only the quantization you want, such as `Q4_K_M`.
6. Start the download.
7. Watch it under **Active Jobs**.
8. Find the finished model under **Local Cache**.

For a gated model, accept its license on Hugging Face and add a read-only `HF_TOKEN` to the container.

## Variables

| Variable | Default | What it means |
|---|---|---|
| `HF_TOKEN` | Empty | Optional read token for private or gated Hugging Face repositories |
| `HF_HUB_DOWNLOAD_TIMEOUT` | `30` | Seconds to wait before a download request times out |
| `HTTP_PROXY` | Empty | Optional HTTP proxy |
| `HTTPS_PROXY` | Empty | Optional HTTPS proxy |
| `NO_PROXY` | `localhost,127.0.0.1` | Addresses that should bypass the proxy |
| `FIX_PERMISSIONS` | `false` | Set to `true` for one start to repair ownership inside existing model folders |
| `HF_HOME` | `/home/hfdownloader/.cache/huggingface` | Cache location inside the container |
| `EXPORT_DIR` | `/exports` | Export location inside the container |

Normally, leave `HF_HOME`, `EXPORT_DIR` and `FIX_PERMISSIONS` at their defaults.

## How the permission fix works

The container starts as root for only a few moments. The entrypoint creates the required directories and assigns them to UID/GID `1000:1000`. It then launches the upstream binary as UID/GID `1000:1000`.

The downloader itself does not remain running as root.

By default, only the required directory entries are corrected. The wrapper does not recursively walk every downloaded model on each restart.

If files were copied in with incorrect ownership, set:

```text
FIX_PERMISSIONS=true
```

Start the container once, wait for initialization, then change it back to `false`. Recursive repair can take time on a large cache.

## Docker Compose

```yaml
services:
  huggingface-model-downloader:
    image: ghcr.io/crywolf203/huggingface-model-downloader-unraid:latest
    container_name: huggingface-model-downloader
    restart: unless-stopped
    ports:
      - "18080:8080"
    environment:
      HF_TOKEN: "${HF_TOKEN:-}"
      HF_HUB_DOWNLOAD_TIMEOUT: "30"
      FIX_PERMISSIONS: "false"
    volumes:
      - /mnt/ai_models/huggingface:/home/hfdownloader/.cache/huggingface
      - /mnt/ai_models/exports:/exports
    command:
      - serve
      - --export-dir=/exports
```

Start it:

```bash
docker compose up -d
```

## Docker CLI

```bash
docker run -d \
  --name huggingface-model-downloader \
  --restart unless-stopped \
  -p 18080:8080 \
  -e HF_HUB_DOWNLOAD_TIMEOUT=30 \
  -e FIX_PERMISSIONS=false \
  -v /mnt/ai_models/huggingface:/home/hfdownloader/.cache/huggingface \
  -v /mnt/ai_models/exports:/exports \
  ghcr.io/crywolf203/huggingface-model-downloader-unraid:latest \
  serve --export-dir=/exports
```

For a gated model, keep the token in the current shell instead of writing it into the command:

```bash
export HF_TOKEN=hf_xxxxxxxxx
```

Then add `-e HF_TOKEN` to the Docker command.

## Updates

The image is based directly on:

```text
ghcr.io/bodaay/huggingfacemodeldownloader:latest
```

A scheduled GitHub Actions check compares the published upstream image digest with the digest recorded in this wrapper. When upstream changes, the wrapper is rebuilt and published automatically.

The wrapper does not independently upgrade application libraries ahead of upstream.

## Security

- Keep the WebUI on a trusted LAN or behind a secured reverse proxy.
- Do not forward the WebUI port directly to the internet.
- Prefer a VPN for remote access.
- Use a read-only Hugging Face token.
- Do not paste tokens into issues or screenshots.
- The application runs as the upstream non-root user after folder initialization.

## Troubleshooting

### Permission denied

The wrapper should prevent this on a new installation. If older files have incorrect ownership:

1. Edit the container.
2. Set `FIX_PERMISSIONS=true`.
3. Apply and let it start once.
4. Change the variable back to `false`.

### WebUI does not open

- Confirm the container is running.
- Confirm host port `18080` is unused.
- Review the container log.
- Keep container port `8080`; only the host port needs to be unique.

### A model is downloaded but another app cannot see it

Some applications cannot use the Hugging Face cache layout. Export the model as plain files, then point the other application at `/mnt/ai_models/exports`.

## Upstream and support

- Upstream application: [bodaay/HuggingFaceModelDownloader](https://github.com/bodaay/HuggingFaceModelDownloader)
- Unraid wrapper issues: [crywolf203/huggingface-model-downloader-unraid/issues](https://github.com/crywolf203/huggingface-model-downloader-unraid/issues)
- Unraid template issues: [crywolf203/unraid-templates/issues](https://github.com/crywolf203/unraid-templates/issues)

Application behavior belongs upstream. Wrapper startup and permission problems belong here.

## License

The wrapper files in this repository are licensed under the [MIT License](LICENSE).

The upstream HuggingFace Model Downloader is a separate project licensed under Apache-2.0. Its source, copyright and license remain with its upstream authors.
