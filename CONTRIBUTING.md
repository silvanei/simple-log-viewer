# Contributing to Simple Log Viewer

Thanks for taking the time to contribute. Bug reports, fixes, features and documentation improvements are all welcome.

This project follows the [Contributor Covenant](CODE_OF_CONDUCT.md). By taking part, you are expected to uphold it.

## Ways to contribute

| I want to… | Do this |
|---|---|
| Report a bug | [Open a bug report](https://github.com/silvanei/simple-log-viewer/issues/new?template=bug_report.yml). The form asks for the image tag, environment and a reproduction — those are what make a report actionable |
| Suggest a feature | [Open a feature request](https://github.com/silvanei/simple-log-viewer/issues/new?template=feature_request.yml) |
| Ask how to configure or run it | Start a [discussion](https://github.com/silvanei/simple-log-viewer/discussions) |
| Report a vulnerability | **Privately**, following [SECURITY.md](SECURITY.md). Never in a public issue |

For anything bigger than a small fix, open an issue or a discussion first. It is cheaper to agree on the approach before the code exists, and this is a small project maintained in spare time — a response can take a few days.

## Development setup

You need Docker and `make`. Everything else runs inside the container.

```bash
make image     # build the development image
make install   # composer install
make serve     # http://localhost:5000
make down      # stop the stack
make sh        # shell inside the PHP container
```

The development stack bind-mounts the repository, so an edit is picked up on the next request. The dev port is **5000**; the published image listens on **8080**.

When running commands from scripts or CI, prefix them with `CI=true` so the Makefile skips the interactive TTY flags:

```bash
CI=true make test
```

## Making a change

1. Branch from an up-to-date `main`, with a descriptive name: `fix/empty-state-wording`, `feat/column-reordering`.
2. Keep it focused. One logical change per pull request — a refactor mixed with a feature is hard to review and hard to revert.
3. Add a test. If it fixes a bug, the test should fail without the fix.
4. Run the checks locally before opening the PR.

| Command | What it does |
|---|---|
| `make test` | PHPUnit |
| `make phpstan` | static analysis at max level |
| `make phpcs` | coding standard (PSR-12 plus the extra rules in `phpcs.xml`) |
| `make phpcbf` | auto-fix what PHPCS can fix |
| `make check` | tests + PHPStan + PHPCS, the same three the CI runs |
| `make infection` | mutation testing — slower, worth it for changes to tested logic |

The coding standard is defined in [`phpcs.xml`](phpcs.xml), not in this document: PSR-12 as the base, with a few project-specific additions. `make phpcs` is the source of truth.

## Commits and pull requests

Commits follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>: <short description>

[optional body]
```

| Type | Use for |
|---|---|
| `feat` | a new capability |
| `fix` | a bug fix |
| `docs` | documentation only |
| `test` | tests only |
| `refactor` | no behavior change |
| `style` | formatting |
| `perf` | performance |
| `ci` | workflows and pipeline |
| `chore` | dependencies, tooling, releases |

Add a scope when it helps: `feat(api): add log filtering`. A breaking change gets a `!`: `feat!: drop the legacy endpoint`.

**The pull request title matters.** This repository uses squash merges, so the PR title becomes the commit message on `main`, and it is validated by the `pr-title` workflow against exactly the types listed above. A PR with a title like "Fix stuff" will be red.

Four checks are required to merge, and they all run automatically:

```
code-linter          make phpcs
code-static-analyse  make phpstan
unit-test            make test
pr-title             the title, against the table above
```

The checks run against your branch merged into `main`, so if `main` moved while you were working, update your branch. Merge commits are not used; the merge button squashes.

## What a good PR looks like

- Explains the problem before the solution — the template has a "Why" section for that.
- Has a test that would fail without the change, when the change is testable.
- Does not touch unrelated files, and does not reformat code it did not need to change.
- Updates the documentation when behavior or setup changes: `README.md`, `docs/API.md`.

There is no need to edit `CHANGELOG.md`. Release notes are generated from the merged PR titles when a release is prepared.

## Releases

Releases are prepared by the maintainer; the process is documented in [RELEASE.md](RELEASE.md). Contributors do not need to create branches called `release/*` or touch the version in `composer.json`.