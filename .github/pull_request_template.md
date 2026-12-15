<!--
The PR title becomes the squash commit message and is validated by the `pr-title`
workflow, so it must follow Conventional Commits: `fix: ...`, `feat(api): ...`.
See CONTRIBUTING.md for the full list of types.
-->

## What

<!-- What changes, in one or two sentences. -->

## Why

<!-- The problem this solves. Link the issue if there is one: Closes #123 -->

## How was it tested?

<!--
Commands you ran and what you observed. If the change is UI-related, a screenshot
or a short description of the manual check is worth more than "works locally".
-->

- [ ] `CI=true make check` passes (tests, PHPStan, PHPCS)
- [ ] New behavior has a test that fails without the change
- [ ] Documentation updated, if the behavior or setup changed

<!--
No need to touch CHANGELOG.md: release notes are generated from the merged PR
titles when a release is prepared.
-->