# Security Policy

## Supported Versions

Only the latest release line receives security fixes. Older releases are not patched.

| Version | Supported |
| ------- | --------- |
| 1.5.x   | Yes       |
| < 1.5   | No        |

The Docker image is published as `silvanei/simple-log-viewer:<version>`, with `<major>.<minor>` and `<major>` moving tags. The `latest` tag always points to the most recent stable release.

## Reporting a Vulnerability

**Please do not open a public issue for security problems.**

Report privately through GitHub's [private vulnerability reporting](https://github.com/silvanei/simple-log-viewer/security/advisories/new) (**Security** tab > **Report a vulnerability**).

A useful report includes:

- the affected version or Docker image tag;
- a minimal reproduction (the HTTP request, command or compose file that triggers it);
- the impact you believe it has;
- a suggested fix, if you have one.

## What to Expect

| Step | Target |
| ---- | ------ |
| Acknowledgement of the report | within 7 days |
| Initial assessment (severity, affected versions) | within 14 days |
| Fix or mitigation for confirmed issues | as soon as practical, in the next patch release |

Confirmed issues are disclosed through a GitHub Security Advisory, with credit in the release notes unless you prefer to stay anonymous.

## Scope

This project is a development tool that renders log data. In scope:

- the HTTP API (`POST /api/logs`) and the SQLite storage layer;
- the HTML/HTMX front end and the Mercure/SSE integration;
- the Docker image, its entrypoint and default configuration.

Out of scope:

- vulnerabilities in third-party base images or Composer dependencies; report them upstream (this repository tracks them through Dependabot and `composer audit`);
- deployments that intentionally expose the viewer to the public internet without authentication, which is not a supported use case.
