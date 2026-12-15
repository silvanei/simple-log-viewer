# Real-time Log Viewer

**One container to watch your logs live.** Send structured log entries over HTTP and see them appear in the browser instantly — then search them with SQLite full-text search, filter by channel or level, and pull nested context out as columns.

[![CI](https://github.com/silvanei/simple-log-viewer/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/silvanei/simple-log-viewer/actions/workflows/main.yaml)
[![Release](https://img.shields.io/github/v/release/silvanei/simple-log-viewer?sort=semver)](https://github.com/silvanei/simple-log-viewer/releases)
[![Docker Pulls](https://img.shields.io/docker/pulls/silvanei/simple-log-viewer)](https://hub.docker.com/r/silvanei/simple-log-viewer)
[![Image Size](https://img.shields.io/docker/image-size/silvanei/simple-log-viewer/latest)](https://hub.docker.com/r/silvanei/simple-log-viewer)
[![License](https://img.shields.io/github/license/silvanei/simple-log-viewer)](LICENSE)
[![PHP](https://img.shields.io/badge/PHP-8.6-777BB4?logo=php&logoColor=white)](https://www.php.net/)
[![Platforms](https://img.shields.io/badge/platform-amd64%20%7C%20arm64-informational)](https://hub.docker.com/r/silvanei/simple-log-viewer/tags)

![The log viewer showing entries from several channels, with colored levels](docs/screenshot.png)

## Why another log viewer

- **Nothing to install besides Docker.** No Elasticsearch, no Logstash, no database server — SQLite with FTS5 ships inside the image.
- **Language-agnostic.** Logs arrive as JSON over `POST /api/logs`, so anything that can make an HTTP request can send to it.
- **Search that is actually a search.** Full-text over message, channel and context, performed by SQLite FTS5 instead of `grep` piped into `less`.
- **Structured context, not a wall of text.** Nested `context` keys can be expanded into their own table columns.
- **Live by default.** Entries stream to the open page over Server-Sent Events; no refresh, no polling.

## Quick start

```bash
docker run -d --name log-viewer \
  -p 8080:8080 \
  -v log-viewer-data:/data/storage \
  silvanei/simple-log-viewer:latest
```

Open <http://localhost:8080>. The database lives in the named volume, so entries survive restarts and image upgrades.

## Send your first log

```bash
curl -X POST http://localhost:8080/api/logs \
  -H 'Content-Type: application/json' \
  -d '{
    "datetime": "2026-12-15T09:12:05.113+00:00",
    "channel": "payment",
    "level": "ERROR",
    "message": "Payment gateway timeout",
    "context": {
      "order_id": "ord_9fK2",
      "gateway": "stripe",
      "attempt": 2,
      "error_code": "ETIMEDOUT"
    }
  }'
```

The entry shows up in the open page immediately, with the context one click away:

![An expanded entry, showing its context keys as rows](docs/screenshot-context.png)

From PHP, any HTTP client works — a Monolog handler, Guzzle, or plain `curl`. The payload shape and the accepted values are in [docs/API.md](docs/API.md):

| Field | Rules |
|---|---|
| `datetime` | ISO 8601 (`2026-12-15T09:12:05+00:00`) or RFC 3339 extended (`…05.113+00:00`) |
| `channel` | 3–255 characters |
| `level` | `DEBUG`, `INFO`, `NOTICE`, `WARNING`, `ERROR`, `CRITICAL`, `ALERT`, `EMERGENCY` |
| `message` | 3–255 characters |
| `context` | JSON object, nested values allowed |

## Features

- 🔄 Live streaming over Server-Sent Events, with a pause button when the feed gets noisy
- 🔍 Full-text search across message, channel and context
- 📊 Nested context rendered as expandable rows, or promoted to table columns
- 🎨 Dark and light themes, remembered between visits
- 🎯 Log levels highlighted by severity
- 🔒 SQLite persistence in a single file
- 🐳 Multi-arch image (`linux/amd64` and `linux/arm64`), published with SBOM and provenance attestations

## Configuration

| Variable | Default | Description |
|---|---|---|
| `DATABASE_DSN` | `/data/storage/logs.db` | Path to the SQLite file. Point it at a mounted volume to keep entries |
| `TZ` | `America/Sao_Paulo` | Timezone used to render timestamps |

## Development

Requirements: Docker, and `make` for the shortcuts.

```bash
make image     # build the development image
make install   # composer install inside the container
make serve     # http://localhost:5000
make down      # stop
make sh        # shell inside the PHP container
```

The development stack publishes **5000** (the image itself listens on 8080) and bind-mounts the repository, so edits are picked up on the next request.

Quality gates, all of which run on every pull request:

```bash
make check        # tests + PHPStan + PHPCS
make test         # PHPUnit only
make phpstan      # static analysis (max level)
make phpcs        # coding standard (PSR-12 + extras)
make infection    # mutation testing
make audit        # composer audit against known advisories
```

## Architecture

- PHP 8.6 with FrankenPHP in worker mode
- SQLite + FTS5 for storage and search
- Server-Sent Events through a Mercure hub
- HTMX and Hyperscript on the front end, no build step

## Documentation

- [API reference](docs/API.md) — endpoints, payload validation, datetime formats
- [Changelog](CHANGELOG.md) — what changed in each release
- [Contributing](CONTRIBUTING.md) — development setup, commit conventions, pull requests
- [Security policy](SECURITY.md) — how to report a vulnerability privately
- [Code of Conduct](CODE_OF_CONDUCT.md)
- [Release process](RELEASE.md) — how a version is prepared and published

## License

[MIT](LICENSE) © Silvanei Soares Santos