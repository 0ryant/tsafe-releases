# tsafe 4.3.0 release notes — draft, unreleased

Release qualification is in progress. The final source commit, release date,
artifact hashes, signatures and channel availability are pending. These notes
do not announce a published 4.3.0 release. Follow the
[rollout checklist](../4.3.0-rollout-draft.md) for the remaining delivery checks.
The [full 4.2-to-4.3 comparison](../4.2.0-to-4.3.0.md) is also a draft,
not a release or installation announcement.

## MCP compatibility fix

The candidate fixes MCP `tools/list` replies that omitted the required `ttlMs`
and `cacheScope` fields under MCP 2026-07-28. That omission caused Claude Code
to reject the list and load no tsafe tools. Both the default and bound-contract
surfaces now return `ttlMs: 0` and `cacheScope: "private"`, with regression,
legacy compatibility and release-proof checks covering the fix.

Thanks to [TheJostler](https://github.com/TheJostler) for reporting and fixing
this bug, including the compatibility tests and release-proof checks. See
[the original report](https://github.com/0ryant/tsafe-releases/issues/5).

The remaining release highlights and platform/channel qualification results
will be completed against the final candidate before publication.
