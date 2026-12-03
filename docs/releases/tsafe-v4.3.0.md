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

## Candidate changes

- V4 encrypts vault names, tags, secret timestamps and history metadata as well
  as values. Older vaults upgrade on the first successful write; retain the
  pinned pre-upgrade snapshot for downgrade recovery because 4.2 cannot read V4.
- Imports have bounded parsing, value-redacted plans, explicit duplicate policy
  and a single-save path. Invalid or unsupported input refuses before mutation.
- `tsafe compose plan` and `check` resolve typed configuration overlays without
  opening the vault or materializing secret values.
- Packaged app discovery and skills bind to the four executables actually
  shipped in the `default-core-full` bundle.
- External rotation retains an unknown outcome if the helper's diagnostic
  output cannot be collected completely.
- Android checkpoint updates preserve the original slot bytes for the
  comparison that guards replacement.

New team YubiKey custody and physical-token qualification are scheduled for
4.4.

See the [comparison](../4.2.0-to-4.3.0.md) for feature boundaries and migration
details. These describe candidate behavior, not public channel availability.

## Source qualification

The revised candidate passed the maintained source-quality and Android JVM
jobs in [ADO run 1254](https://dev.azure.com/0ryant/63295fa7-ab4b-40db-b9b8-a235308aaa6b/_build/results?buildId=1254).
The run covered 666 Python tests (9 skipped) and 2,473 passing Rust tests
(37 ignored), with zero failures. All 58 Android JVM tests passed across the
signed handoff and checkpoint-controller suites. Device qualification and
release archive builds remain pending.

## Earlier binary draft

Candidate source `4e38ae6d60c4ab2189d78d711458d826feac91c3` passed the
source-quality job in [ADO run 1253](https://dev.azure.com/0ryant/63295fa7-ab4b-40db-b9b8-a235308aaa6b/_build/results?buildId=1253):
664 Python tests (9 skipped), and 2,471 top-level Rust tests passed with
35 ignored and no failures. The Rust total includes all 91 MCP tests.

Windows and Linux x86_64 candidate archives passed native vault and MCP smoke
checks. Linux aarch64 packages were cross-built and statically checked; native
ARM execution remains open. Intel macOS passed vault smoke but failed the
positive MCP execution check because its opened-executable launch backend is
unsupported. There is no Mac candidate archive from this run. Four Mac refusal
cases and 28 Android JVM fixtures passed; neither establishes production mobile
or positive Mac support. The iOS witness job passed 49 Swift fixture tests and
50 Rust-linked Swift tests on an Intel Mac, and compiled/linked an unsigned
x86_64 iOS Simulator app. The app was not executed; this does not establish
physical-device custody, production provisioning or store distribution.

The ADO run finished failed: seven jobs succeeded, and the Mac positive runtime
job failed. Passing individual jobs does not make the whole run green.

The unsigned draft files do not establish final installed behavior, package
signatures, complete program qualification or a published channel. Keep the
existing 4.2.0 installation baseline until promotion is complete.
