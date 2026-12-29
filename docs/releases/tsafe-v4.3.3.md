# Get started with tsafe 4.3.3

Source commit `c66381a8d9222c90bd817214d60f616418b8b3ce`. [Release assets](https://github.com/0ryant/tsafe-releases/releases/tag/tsafe-v4.3.3) · [SHA256SUMS.txt](https://github.com/0ryant/tsafe-releases/releases/download/tsafe-v4.3.3/SHA256SUMS.txt) · [Detached signature](https://github.com/0ryant/tsafe-releases/releases/download/tsafe-v4.3.3/SHA256SUMS.txt.asc)

See the [4.2.0 to 4.3.3 comparison](../4.2.0-to-4.3.3.md) for distribution
scope, compatibility changes, and how the security features are qualified.

## Install the four-tool bundle

Check the [release page](https://github.com/0ryant/tsafe-releases/releases) for assets published for 4.3.3 and check each package manager for the exact version. The default bundle contains `tsafe`, `tsafe-ui`, `tsafe-agent`, and `tsafe-mcp`. The distribution targets a Windows x64 ZIP, Linux x64 and ARM64 tarballs, DEBs and RPMs, and an Apple Silicon macOS tarball. The Linux upgrade matrix uses Ubuntu 24.04 and Fedora 44. DEBs require `libc6` 2.39 or newer, and RPMs require glibc 2.39 or newer.

For an archive, compare the signing key fingerprint with the trusted release information. Then verify the detached signature with `gpg --verify SHA256SUMS.txt.asc SHA256SUMS.txt` and compare the selected file's SHA-256. On Windows, use `Get-FileHash -Algorithm SHA256 <path>`. On Linux, use `sha256sum <path>`. For a package manager, check that its index lists 4.3.3 before upgrading. Older binaries installed through another channel can still take precedence on PATH.

For a Cargo installation, use Rust 1.98 or later. The `tsafe` meta-crate installs the CLI, agent, MCP server, browser native host, and tray. The portable and OS package bundles include the standalone terminal UI. Use `tsafe-cli` for the CLI alone. Install a version after it appears on crates.io. On Linux, the Cargo meta-crate also needs the GTK3, AppIndicator, XDO, and D-Bus development libraries for the tray.

~~~text
cargo install tsafe --version 4.3.3 --locked
cargo install tsafe-cli --version 5.0.0 --locked
~~~

Run `tsafe --version`. Use `Get-Command tsafe -All` in PowerShell or `command -v tsafe` in a Unix shell to confirm which copy your shell will run. For MCP, run `tsafe-mcp --version` in the environment that will launch it.

## Upgrade before writing to an older vault

1. Back up the existing vault and confirm the profile you intend to upgrade. If you use legacy Git sync, review authenticated generation sync before your first write. Run `tsafe sync-generation --help` to see the separate signed workflow. Legacy `tsafe sync` refuses v4 vaults.
2. Install 4.3.3. The first successful write upgrades an older vault to v4 and saves a pinned copy of the original. Keep that exact snapshot. Vault v4 encrypts secret names and inventory metadata.
3. Verify your current data and history in 4.3.3 before changing the vault password. To roll back, preserve a separate copy of the current vault, locate the pinned snapshot with `tsafe snapshot list`, and restore it with the 4.3.3 binary before switching back. Then check the restored vault with the older client.

~~~text
tsafe --profile <profile> snapshot list
tsafe --profile <profile> snapshot restore --snapshot "<exact-pre-upgrade-path>"
~~~

Changes made only after the snapshot are absent from the restored vault. Password rotation can make an older snapshot ineligible for in-place restore, so verify recovery before rotating.

## Choose how a new vault unlocks

When you run `tsafe init` interactively, choose the automation and HTTPS protection appropriate to that profile.

- `allow` permits unattended access with a supported unlock method.
- `require-explicit` requires `TSAFE_NONINTERACTIVE=1` for each unattended process, including agent startup.
- `interactive-only` limits access to an eligible terminal with a password or OS quick unlock. Use a separate profile for agent, MCP, or CI workflows.

Run `tsafe set KEY` in an eligible terminal for masked value entry. On a profile that permits it, `TSAFE_PASSWORD` supplies the vault password independently of that value prompt. CI and explicit noninteractive mode suppress the value prompt. Pipe the value from an approved source when automating. The CLI reads the full stream, preserves interior newlines and whitespace, and removes one final line ending.

On Windows, use `tsafe biometric enable` or `tsafe biometric re-enroll` in a terminal with `TSAFE_PASSWORD`, `CI`, and `TSAFE_NONINTERACTIVE` unset. Enter the current vault password at the masked prompt. Windows quick unlock uses Credential Manager.

## Set up skills and local MCP

~~~text
tsafe skills list
tsafe skills show tsafe-mcp
tsafe skills check
tsafe skills install --target ./reviewed-skills --dry-run
~~~

Choose an explicit skills directory and review conflicts before installing. The CLI installs six embedded guides and a receipt. The default bundle carries four skill files under `share/tsafe/skills`. Choose a directory supported by your agent host. [Codex skills](https://learn.chatgpt.com/docs/build-skills) · [Claude Code skills](https://code.claude.com/docs/en/skills#where-skills-live)

Start with a disposable profile and an existing absolute project path. Create a contract named `example` in the project's `.tsafe.yml`. Pick an executable you control that can safely run without secrets.

~~~yaml
contracts:
  example:
    allowed_secrets: []
    required_secrets: []
    allowed_targets:
      - '<absolute-path-to-approved-executable>'
    trust_level: hardened
~~~

The example below prints a local Codex stdio configuration. The other config generators target Claude Desktop (`claude`), Continue, Cursor, and Windsurf. Existing config values and an exported `TSAFE_AGENT_SOCK` can appear in previews. Keep output local and unset the locator when previewing. Before using a contract that delivers secrets, unlock the exact bound profile using `tsafe --profile work agent unlock` and keep its activation output private.

~~~text
tsafe --profile work mcp status
tsafe --profile work mcp config codex --name tsafe-work --contract example --workdir "<absolute-project-path>"
~~~

Review the generated config and the exact `tsafe-mcp` executable it resolves. Start with `tsafe_mcp_status` to confirm the binding. Preview the operation with `show_exec_plan`, then use `run_contract_command` for a reviewed target. Unbound command execution defaults to denial. Review and configure the allowed targets before migrating a legacy setup. For several pre-reviewed bindings, use the startup-validated, digest-pinned catalog and supply opaque IDs through the operator. Keep secrets out of command output.

On Apple Silicon, bound execution requires an admitted native Mach-O
executable. Use the bound tools to verify the command and working directory.
The packaged Mac checks covered command timeout, cancellation, and
cleanup after owner, observer and anchor loss.

## Diagnose MCP setup

~~~text
tsafe mcp doctor --provenance --json
tsafe mcp doctor --provenance --expected-sha256 <approved-binary-sha256> --json
tsafe mcp catalog-check --authority-catalog "<absolute-catalog-path>" --authority-catalog-sha256 <approved-catalog-sha256> --json
~~~

Use the provenance check to see which companion the tsafe CLI resolves before launching the host. It reports the path, selection source, and SHA-256. Compare it with an approved digest to catch a stale copy. A host running with a different PATH needs its own resolution check.

Use the catalog check before enabling the opaque broker. It validates the digest, schema, and local bindings without opening vaults or starting MCP. A clean result covers the pinned content and its local references. Server startup still checks the live environment.

## Team vaults and credential exposure

Software hybrid custody supports rotating the vault data-encryption key when a member is removed. Rotate or revoke exposed credentials at their issuing services. A copied or decrypted value can remain with a former holder after a vault membership change. Verify that the issuer rejects the old credential and accepts its replacement. Physical YubiKey custody is planned for 4.4.

Thanks to [TheJostler](https://github.com/TheJostler) for the MCP tool-list cache compatibility fix.

## Signed release asset digests

| Asset | SHA-256 |
| --- | --- |
| `tsafe-4.3.3-1.aarch64.rpm` | `48142ea6cfd35f4f283548eeddf8603c23581cade587020e395db12e60fe233f` |
| `tsafe-4.3.3-1.x86_64.rpm` | `19ab9b3de36c39df37ec0eb11835c3759e9d0a0bd529d33f78fae847686a5c10` |
| `tsafe-4.3.3-default-core-full-aarch64-apple-darwin.tar.gz` | `63bcd3cea59570ac52c25d289ceda5466a4e0c356f6cdcec85306c9dce46df92` |
| `tsafe-4.3.3-default-core-full-aarch64-unknown-linux-gnu.tar.gz` | `8e0ec24dbf7573e7e54348ac3691a4b58217aeac2f90e9c581fb81338771a098` |
| `tsafe-4.3.3-default-core-full-x86_64-pc-windows-msvc.zip` | `a167d925ef22fa59612aeccecf7936789186609bd8c84aadcfce51c38b75fdc8` |
| `tsafe-4.3.3-default-core-full-x86_64-unknown-linux-gnu.tar.gz` | `e585ac0cd1f62ad979d54f27ed447322ec00709fe1b2a9100caf56a1b0d1835f` |
| `tsafe_4.3.3-1_amd64.deb` | `a578112c162aef121cc8e7952b5b7827e069a85d07f8db21282b89c0ec70705e` |
| `tsafe_4.3.3-1_arm64.deb` | `3751932bba8c8081b59862b4d8ad3ea8115002973f21eef5be40aaa25f4fb581` |
