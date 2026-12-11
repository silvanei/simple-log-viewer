# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.6.2] - 2026-12-11

Patch release with two fixes found by an end-to-end run against the running application, both in the search experience.

### Fixed
- **HTMX warned about a selector that matched nothing** — the search input declared `hx-include=".fields"`, but those hidden inputs are only created after the user picks an extra column (`createSelectedFieldsInput()`). A first-time visitor has none, so every page load and every search logged `The selector ".fields" on hx-include returned no matches!`. Measured in the browser: 13 occurrences in a short session, 33 in a tab that went through several searches. The target is now `closest .search-container`, which always exists and still picks the hidden inputs up once they are created
- **The empty state claimed a search that never happened** — with an empty table and no search term, the screen announced "No log entries found matching your search", disagreeing with the live region in `scripts.js`, which says "No log entries found". The search term is now passed to the view and the wording follows it

### Test
- `HomeActionTest` resolves the `hx-include` selector against the rendered page and fails if it matches no element, instead of asserting the attribute string
- `SearchActionTest` covers both empty-state wordings, with and without a search term
- `CI=true make check`: 294 tests / 1027 assertions, PHPStan and PHPCS clean
- Browser re-verification after the fix: fresh tab with cleared storage → 0 console errors; search, column selection (`?search=payment&fields[]=context.order_id`) and both empty states behave as expected

## [1.6.1] - 2026-12-10

Patch release. Nothing changes in the application code: what changes is how the image is built, verified and published — and what is allowed to run inside the pipeline.

### Security
- **Every third-party action is pinned to a full commit SHA** — 15 references across `check`, the release workflow, `pr-title` and the `dev-image` composite action, each keeping a `# vN` comment so Dependabot can still bump them. `docker/login-action` carries `DOCKERHUB_TOKEN`, so a repointed tag there was the weakest link in the chain
- **`sha_pinning_required` enabled** — the repository now refuses to run any workflow that references an action by tag
- **`allowed_actions` restricted to an allowlist** — GitHub-owned actions plus `docker/{setup-buildx,setup-qemu,metadata,login,build-push}-action` and `amannn/action-semantic-pull-request`
- **Release tags are immutable** — the `v*` ruleset blocks both update and deletion, with no bypass actor, so a published tag can never be moved to point at different code

### Added
- **`linux/arm64` images** — the tool now runs natively on Apple Silicon and ARM servers; the release builds `linux/amd64,linux/arm64` through QEMU. Note that `latest`, `1`, `1.6` and `1.6.1` become multi-arch only with this release: everything published before v1.6.1 is `amd64`-only
- **SBOM and SLSA provenance attestations** — every image carries a signed-in-transit SPDX SBOM (242 packages) and a `slsa.dev/provenance/v1` statement, one attestation manifest per platform, readable straight from the registry index

### Changed
- **Release is gated by the same checks as a pull request** — `check` became a reusable workflow (`workflow_call`) and `build-and-push` declares `needs: check`. Until now a push to `main` published `edge` without running a single test; a broken merge would have shipped
- **Development image is cached between runs** — a `dev-image` composite action builds it through BuildKit with a `type=gha` layer cache. Measured effect: `Build development image` 55s → 14–20s, and a whole check job 67s → 25–34s
- **Push to `main` runs the checks too** — the `check` workflow now triggers on `main` as well as on pull requests, which is what makes the release gate real

### Fixed
- **Release notes extraction** — the `## [version]` heading was being duplicated inside the GitHub Release body, and the version was interpolated into the shell with `${{ github.ref_name }}`. Extraction is now `awk` by exact prefix with the version coming from `env:`, plus `--verify-tag` and an explicit guard so an empty section fails the release instead of publishing empty notes
- **`composer.lock` content hash** — bumping `version` in `composer.json` invalidates the lock hash; `composer update --lock` keeps `composer validate` clean

### Maintenance
- `composer validate` and `composer audit --locked` run on every pull request; `make validate` added and `make audit` now audits the lock file
- `timeout-minutes` on every job (15 for checks, 30 for the release) and a `concurrency` group that cancels superseded pull request runs without ever cancelling a release
- `docker/setup-qemu-action@v4` added to the release pipeline

### Test
- `CI=true make test`: 291 tests / 1018 assertions on PHP 8.6.0
- Release gated end to end: `check` jobs (64–76s) complete before `build-and-push` starts, on the first `main` push after the change
- Multi-arch verified against the registry index: `edge` exposes `amd64` + `arm64` plus two attestation manifests carrying the SPDX SBOM and the SLSA provenance
- Pipeline re-run under the new `sha_pinning_required` + allowlist rules to prove the pinned actions still resolve — all four jobs green

## [1.6.0] - 2026-12-09

### Security
- **Add `SECURITY.md`** — supported versions (only the latest release line), the private reporting channel, response targets (7 days to acknowledge, 14 days for an initial assessment), scope and out-of-scope
- **Enable private vulnerability reporting (GHSA)** — `CONTRIBUTING.md` previously pointed contributors to an informal e-mail channel; issues can now be reported privately through the Security tab
- **Enable Dependabot alerts and security updates** — the two CVEs patched manually in v1.4.5 are now opened automatically
- **Add `.github/dependabot.yml`** — weekly updates for `composer`, `github-actions` and `docker`, minor+patch grouped per ecosystem, commit prefixes compatible with git-cliff (`chore(deps)`, `ci(deps)`)

### Changed
- **CI checks are now required to merge** — `main` requires `code-linter`, `code-static-analyse`, `unit-test` and `pr-title` with `strict=true`; previously the required list was empty and pull requests could merge red
- **Squash-only merges** — `allow_merge_commit` and `allow_rebase_merge` disabled; `squash_merge_commit_title` set to `PR_TITLE`, so the pull request title becomes the commit message and Conventional Commits reach `CHANGELOG.md` intact
- **Conventional Commits enforced on pull request titles** — new `pr-title` workflow validates `feat|fix|docs|test|refactor|style|chore|perf|ci`
- **`latest` is published only from release tags** — the release workflow used `type=raw,value=latest,enable={{is_default_branch}}`, which made every push to `main` republish `latest`; it now uses `flavor: latest=auto`, so `latest` moves only on a semver tag and `main` publishes just `edge`
- **Branch hygiene** — `delete_branch_on_merge` and `allow_update_branch` enabled

### Maintenance
- `actions/checkout` 4 → 7 (both workflows)
- `docker/metadata-action` 5 → 6
- `docker/login-action` 3 → 4
- `docker/setup-buildx-action` 3 → 4
- `docker/build-push-action` 6 → 7
- `nikic/fast-route` 1.3.1 → 1.4.0, `phpstan/phpstan` 2.4.0, `phpunit/phpunit` 13.5.1

### Test
- `CI=true make test`: 291 tests / 1018 assertions on PHP 8.6.0
- All four required checks green on each of the six dependency pull requests
- Six release runs on `main` completed successfully after the action major bumps
- Docker Hub: `edge` advanced on every `main` push while `latest` stayed on the `1.5.0` digest, confirming the `latest` fix

## [1.5.0] - 2026-12-04

### Security
- **Bump FrankenPHP to 1.14.1** — security release fixing 3 vulnerabilities, two rated high (a use-after-free in `getenv()` when the OPcache JIT is enabled, and a NUL byte issue)

### Changed
- **Bump the Docker base image to `dunglas/frankenphp:1.14.1-php8.6.0-alpine` in all 3 stages** (development, builder, production)
  - PHP 8.5.13 → 8.6.0, FrankenPHP 1.14.0 → 1.14.1, Caddy 2.11.9
  - Composer stays at 2.11.3, the latest stable release
  - `composer.json` and `README.md` now require PHP 8.6.0+
  - `composer.lock` regenerated via `composer update --lock` (platform and content-hash only; also fixes the stale hash left by the v1.4.5 release)
- **Replace xdebug with turbocov in the development image** — the PHP 8.6 base no longer ships PEAR/`pecl`, and xdebug/pcov do not support PHP 8.6 yet
  - `mbstring` installed via `install-php-extensions` (required by PHPUnit; production does not need it)
  - `turbocov` 0.1.3 compiled with `--enable-turbocov-impersonate-pcov`, pinned by tag and SHA256; `pcov.directory=/app/src`
  - the extension is dev-only: the production image has no composer, coverage driver or build tools

### Test
- `CI=true make check`: 291 tests / 1018 assertions on PHP 8.6.0; PHPStan at max level with 0 errors; PHPCS PSR-12 clean; no PHP 8.6 deprecation notices
- `CI=true make test-coverage`: HTML report generated with turbocov
- `CI=true make infection`: 206 mutations, 195 killed, 10 undetected; 100% mutation code coverage, MSI 95% (identical to the baseline; ~15s vs ~19s)
- `composer audit`: 0 advisories; `composer check-platform-reqs` fully satisfied
- Production smoke test: HTTP 200, `X-Powered-By: PHP/8.6.0`, `sse-connect="/.well-known/mercure?match=logs"`, running as `www-data`
- SSE validated in a real browser: `POST /api/logs` returns 201 and the new line is rendered without reload (~110 ms); no console errors besides the pre-existing `hx-include=".fields"` warning

## [1.4.5] - 2026-12-02

### Security
- **Patch CVE-2026-119193 (phpunit) and CVE-2026-135803 (symfony/filesystem)** — `phpunit/phpunit` 13.4.3 → 13.4.8 (medium: local code execution by other users via the shared temporary directory used by PHPT/coverage) and `symfony/filesystem` 8.1.9 → 8.2.0 (path escape)
- `composer audit` reports 0 advisories after the patches

### Changed
- **Update Composer dependencies (dev toolchain)** — `phpstan/phpstan` 2.3.1 → 2.3.7, `infection/infection` 0.35.8 → 0.35.15, `phpunit/php-code-coverage` 14.4.1 → 14.5.2, `nikic/php-parser` 5.9 → 5.10, `nyholm/psr7` 1.8.2 → 1.8.3, `symfony/console`, `symfony/finder` and `symfony/string` 8.1.x → 8.2.0, `symfony/polyfill-*` 1.43.0 → 1.43.3/1.44.0, plus transitive packages (`laravel/serializable-closure` v2.1.0 → v2.2.0, `fidry/cpu-core-counter` 1.4.1 → 1.5.0, `justinrainbow/json-schema` 6.13.1 → 6.16.0, among others); `composer outdated` returns empty afterward
- **Bump Docker base image to `dunglas/frankenphp:1.14.0-php8.5.13-alpine` in all 3 stages** (development, builder, production)
  - PHP 8.5.12 → 8.5.13, FrankenPHP 1.13.2 → 1.14.0, Caddy 2.11.7 → 2.11.9
  - Composer 2.10.3 → 2.11.3; `composer.lock` regenerated via `composer update --lock`
  - `composer.json` and `README.md` now require PHP 8.5.13+
- **Declare `license: MIT` in `composer.json`**
- **Update `phpunit.xml` XML Schema** from XSD 11.2 to 13.4

### Test
- `CI=true make check`: 291 tests / 1018 assertions, PHPStan at max level with 0 errors, PHPCS PSR-12 clean
- `CI=true make infection`: 206 mutations, 195 killed, 10 undetected; 100% mutation code coverage, MSI 95% (identical to the 1.4.4 baseline)
- `composer audit`: no security vulnerability advisories
- Runtime smoke test: the dev image boots and sends `X-Powered-By: PHP/8.5.13`; Mercure accepts `?match=logs` without returning HTTP 400; SSE validated in the browser — `POST /api/logs` returns 201 and the new line is rendered in 22 ms; the production image (`-target production`) builds and runs as `www-data`, with no Caddy/FrankenPHP configuration errors
- The SSE endpoint still emits the `Received new log` signal and the client still reloads `/search` via htmx — pre-existing behavior, not changed by this update

## [1.4.4] - 2026-10-22

### Fixed
- **SSE regression from 1.4.3:** restore real-time log updates broken by the FrankenPHP 1.13 / Mercure 1.0 upgrade
  - The Mercure 1.0 hub changed the subscribe query parameter from `topic` to `match`; the legacy `topic` parameter is only honored by a hub built with the `deprecated_topic` compatibility tag, which FrankenPHP does not set
  - Symptom: the browser `EventSource` failed with `HTTP 400` — `unknown topic matcher query parameter: "topic" (use "match" or "match_urlpattern")` — and automatic log refresh stopped working
  - `templates/layout.phtml`: `sse-connect` now uses `/.well-known/mercure?match=logs`
  - Log ingestion via `POST /api/logs` was never affected, because `MercurePublisher` uses FrankenPHP's native `mercure_publish()` rather than HTTP
- Remove the unreachable HTTP fallback from `MercurePublisher`; it pointed at `http://localhost:5000` and used the Mercure 0.x form-post protocol

### Changed
- Document the corrected SSE endpoint in `docs/API.md`

### Test
- `HomeActionTest` hardcoded `sse-connect="...?topic=logs"`, so it kept passing while the SSE endpoint was broken. The assertion now expects `?match=logs`
- Add `testInvokeSseEndpoint_ShouldNotUseLegacyTopicParameter`, rejecting `?topic=` anywhere in the rendered page
- Add `testInvokeSseEndpoint_ShouldUseTopicMatcherParameter`, parsing every `sse-connect` attribute and requiring the `match` key with no `topic` key — validates the endpoint by shape instead of a literal string
- `make check`: 291 tests / 1018 assertions, PHPStan (max level) 0 errors, PHPCS PSR-12 clean
- `make infection`: 100% mutation code coverage, MSI 95%
- Verified end-to-end against the built container: with `?match=logs` opened as `text/event-stream`, a log posted to `/api/logs` is delivered over the SSE stream

### Notes
- Version `1.4.3` remains published and tagged: it is the CVE fix release. Moving a published tag would break the tag-to-digest link of already-distributed images, so this fix ships as `1.4.4`
- `POST /api/logs` returns `400` when the `context` field is missing. This is pre-existing behavior, identical on 1.4.2 and 1.4.3, not a regression — but `docs/API.md` does not mark `context` as required

## [1.4.3] - 2026-10-22

### Security
- **Critical:** Patch CVE-2026-109618 (RCE via OOM corruption) and CVE-2026-109619 (RCE via stale global state) — "PHP2Shell", CVSS v4.0 9.2, unauthenticated remote code execution in PHP core. Affects FrankenPHP, PHP-FPM, mod_php, php-cgi and LiteSpeed. Fixed in PHP 8.5.12; there is no complete configuration workaround
- Require `php >= 8.5.12` in `composer.json` so vulnerable patches (8.5.0 – 8.5.11) are rejected at install time
- Upgrade FrankenPHP 1.12.7 → 1.13.2, which carries 5 security fixes of its own (2 rated high: Windows document-root escape `GHSA-868c-7h7m-mmj9` and header spoofing through dot-form header names `GHSA-qcrp-8483-f2f2`)

### Changed
- Update Docker base image to `dunglas/frankenphp:1.13.2-php8.5.12-alpine` (all 3 stages: development, builder, production)
  - PHP 8.5.11 → 8.5.12
  - FrankenPHP 1.12.7 → 1.13.2
  - Caddy 2.11.4 → 2.11.7 (Slowloris protection, 16 KiB default header limit, reverse proxy fixes)
- Update composer dependencies (22 packages, no downgrades, no removals)
  - `phpstan/phpstan` 2.2.15 → 2.3.1
  - `phpunit/phpunit` 13.3.4 → 13.4.3
  - `infection/infection` 0.35.4 → 0.35.8
  - `phpunit/php-code-coverage` 14.3.3 → 14.4.1
  - `symfony/console`, `symfony/filesystem`, `symfony/finder`, `symfony/process`, `symfony/string` 8.1.x → 8.1.9
  - `symfony/polyfill-*` 1.41.0/1.42.0/1.38.2 → 1.43.0
  - `sanmai/pipeline` 7.10 → 7.12, `webmozart/assert` 2.4.1 → 2.5.0
  - `fidry/cpu-core-counter` 1.3.0 → 1.4.1, `justinrainbow/json-schema` 6.12.0 → 6.13.1
  - `sebastian/environment`, `sebastian/git-state`, `sebastian/version`, `phpunit/php-text-template` patch/minor updates
- Document the minimum supported runtime as PHP 8.5.12+ in `README.md`

### Test
- `make check`: 289 tests / 1010 assertions passing, PHPStan (max level) 0 errors, PHPCS PSR-12 clean (48 files)
- `make infection`: 100% mutation code coverage, MSI 95%
- `composer audit`: no security vulnerability advisories
- Production image smoke test: `HTTP 200` on `/`, `X-Powered-By: PHP/8.5.12`, FrankenPHP 1.13.2 / Caddy 2.11.7 — no Caddy config errors (neither `num_threads` nor Mercure JWT is used, so the 1.13 upgrade notes do not apply)

## [1.4.2] - 2026-09-23

### Changed
- Update Docker image dependencies
  - FrankenPHP 1.12.3 → 1.12.7 (all 3 stages: development, builder, production)
  - Composer 2.10.2 → 2.10.3
  - git-cliff 2.13.1 → 2.14.2
- Update composer dev dependencies
  - `infection/infection` 0.34.0 → 0.35.4 (major)
  - `phpstan/phpstan` 2.2.5 → 2.2.15
  - `phpunit/phpunit` 13.2.4 → 13.3.4
  - `squizlabs/php_codesniffer` 4.0.1 → 4.0.4
- Remove user mapping from Makefile for rootless Docker
- Add `.zed` directory to `.gitignore`

### Security
- Fix CVE-2026-67434 (OS command injection) in `squizlabs/php_codesniffer` — upgrade to `4.0.4`
- `composer audit` now passes with zero vulnerabilities

### Test
- Rename redundant `#[Before]` hooks in `setUp()` template methods to dedicated method names (fixes PHPUnit warnings that blocked Infection)

## [1.4.1] - 2026-07-20

### Changed
- Update Docker image dependencies
  - FrankenPHP 1.11.2 → 1.12.3
  - Composer 2.9.2 → 2.10.2 (includes security fixes)

### Security
- Add multi-stage production build to remove composer binary from final image
- Move `COMPOSER_ALLOW_SUPERUSER=1` to only RUN instructions (not global ENV)
- Update `.dockerignore` with additional security patterns (`.git`, `.env*`, `*.pem`, `*.key`, `*.cert`, `*.log`, `.github`, `*.md`)

## [1.4.0] - 2026-07-15

### Changed
- Update all direct dependencies to latest versions
  - `nikic/fast-route` 1.3.0 → 1.3.1 (patch)
  - `phpstan/phpstan` 2.1.39 → 2.2.5 (minor)
  - `infection/infection` 0.31.9 → 0.34.0 (major)
  - `phpunit/phpunit` 12.5.12 → 13.2.4 (major)
  - `respect/validation` 2.4.12 → 3.1.2 (major)
- Migrate Respect Validation to v3 (ValidatorBuilder, isValid(), length() syntax)

### Documentation
- Update AGENTS.md with correct commands and remove Composer references

## [1.3.3] - 2026-07-15

### Added
- Add Makefile targets for test-coverage, phpcbf, audit, and outdated
  - `make test-coverage` - Run tests with HTML coverage report
  - `make phpcbf` - Run PHP Code Beautifier and Fixer
  - `make audit` - Run Composer security audit
  - `make outdated` - Check for outdated Composer dependencies

### Fixed
- Correct typos across CSS, PHP, templates, and docs
  - `wraper` → `wrapper` (CSS class name, 12 occurrences)
  - `renderAdidionalKey` → `renderAdditionalKey` (method name, 14 occurrences)
  - `renderAdidionalField` → `renderAdditionalField` (method name, 2 occurrences)
  - `$aditionalKey` → `$additionalKey` (parameter name, 2 occurrences)
  - `$flattenWithDotsentry` → `$flattenWithDotsEntry` (variable name, 8 occurrences)
  - `;;` → `;` (double semicolon in CSS, 1 occurrence)

## [1.3.2] - 2026-07-07

### Added
- GitHub Release is now automatically created when a git tag is pushed
  - Uses `gh release create` (GitHub CLI) — no third-party actions required
  - Release notes are extracted from `CHANGELOG.md` matching the version
  - Only triggers on tags (`v*.*.*`), not on branch pushes

## [1.3.1] - 2026-07-07

### CI/CD
- Added Docker semantic tags and conventional commits support
  - CI generates Docker images with semantic tags on git tag pushes (`v*.*.*`)
  - Adopted [Conventional Commits](https://www.conventionalcommits.org/) for all commits
  - Added `cliff.toml` for automated changelog generation with [git-cliff](https://git-cliff.org)
  - Created comprehensive `RELEASE.md` with step-by-step release guide
  - Added `changelog` and `build-production` targets to Makefile

### Fixed
- Installed git-cliff v2.13.1 binary in Docker development image for reliable changelog generation
  - Previously depended on external `orhunp/git-cliff` Docker image which failed with libgit2 errors
  - Updated Makefile `changelog` target to run git-cliff via the project's own Docker container
  - Updated RELEASE.md documentation for the new Docker-based workflow

## [1.3.0] - 2026-02-17

### Changed
- Migrated from ReactPHP to FrankenPHP as the HTTP server
  - Replaced ReactPHP with FrankenPHP (PHP 8.5) for improved performance
  - Switched from custom SSE implementation to Mercure Hub for real-time updates
  - Updated all HTTP response types from React\Http\Message to PSR-7 (Nyholm)
  - Removed GzipMiddleware (now handled by Caddy)
  - Removed StaticFileMiddleware (now handled by Caddy)
  - Updated Application.php to implement PSR-15 RequestHandlerInterface

### Technical Details
- Server: FrankenPHP 1.11.2 with Caddy web server
- HTTP Standard: PSR-7 (Nyholm\Psr7) and PSR-15
- Real-time: Mercure Hub (built into FrankenPHP/Caddy)
- SSE Endpoint: `/.well-known/mercure?match=logs`
- Worker mode enabled for persistent memory and better performance
- Added `enable_full_duplex` configuration in Caddy for SSE support

### Dependencies Updated
- Removed: `react/http`, `clue/sse-react`
- Added: `nyholm/psr7`, `nyholm/psr7-server`, `psr/http-message`, `psr/http-server-handler`, `psr/http-server-middleware`

### Enhanced
- Enhanced datetime field validation in API logs endpoint to support both ISO 8601 and RFC 3339 Extended formats
  - **Backward Compatible**: Still accepts ISO 8601 format: `2025-05-04T12:00:00+00:00` (original format)
  - **New Support**: Also accepts RFC 3339 Extended format: `2025-05-04T12:00:00.000+00:00` (with microseconds)
  - No breaking changes - existing integrations continue to work without modification
  - Updated API documentation with detailed format requirements and examples for both formats
  - Added comprehensive test coverage for both datetime validation formats
  - Enhanced validation logic to accept either format automatically

### Added
- Detailed datetime format validation examples in API documentation
- Code examples for generating valid datetime strings in PHP, JavaScript, Python, and bash
- Comprehensive test cases for datetime format validation
- Documentation of supported and unsupported datetime formats

### Technical Details (Datetime)
- Enhanced validation to support both `v::dateTime('Y-m-d\TH:i:sP')` (ISO 8601) and `v::dateTime(DateTimeInterface::RFC3339_EXTENDED)` formats
- **ISO 8601 format**: `2025-05-04T12:00:00+00:00` (backward compatible)
- **RFC 3339 Extended format**: `2025-05-04T12:00:00.000+00:00` (new option)
- Supported microsecond formats for RFC 3339 Extended: `.000`, `.123` (3 digits maximum)
- Unsupported formats: 6-digit microseconds, Z notation for UTC
- All timezone offsets are supported: `+00:00`, `-03:00`, `+05:30`, etc.

### Usage Examples
Both formats are now supported - no migration required:

**ISO 8601 format (continues to work):**
```json
{
  "datetime": "2025-05-04T12:00:00+00:00"
}
```

**RFC 3339 Extended format (new option):**
```json
{
  "datetime": "2025-05-04T12:00:00.000+00:00"
}
```

See the [API Documentation](docs/API.md#datetime-format-support) for detailed format specifications and language-specific examples.

## [1.2.0] - 2025-05-04