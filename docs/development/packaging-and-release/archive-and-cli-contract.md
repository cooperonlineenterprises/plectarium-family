# Release archive and baseline CLI contract

Rust, Go and bundled Python releases expose the same archive entries and baseline commands. The capability owner keeps its engine, product semantics and release authority. A clean, supported host can use a release offline without installing a language runtime, compiler, virtual environment or specialist binary. This is local engineering guidance for release authors under Rules 2 and 3. The packet retains authority over its interface invariants and provisional manifest. [Packaging guidelines](../interface-language-and-packaging-guidelines.md) · [Interface conventions](../../../standalone-capability-family-packet-v1/spec/interface-conventions.md) · [Release guide](./README.md)

## Archive root

One archive targets one tool, version, OS and architecture. The tool name must match the complete ASCII expression `[a-z0-9][a-z0-9._-]*`. Place the payload at the archive root or inside exactly one top-level directory named `<tool>-<version>-<platform>/`. A wrapped archive contains only that directory and its contents.

The payload root has a closed layout. It contains `bin/`, `manifest.json`, `SHA256SUMS` and `LICENSE`. The only additional entries allowed are `SKILL.md`, `THIRD_PARTY_NOTICES/`, `SBOM.spdx.json`, `lib/` and `runtime/`, subject to the conditions below. An extra root file such as `README.md` fails qualification even if inventoried. Paths are relative to the payload root and use the exact case shown.

| Path | Presence | Contents |
| --- | --- | --- |
| `bin/<tool>` or `bin/<tool>.exe` | Required | One public executable entry point, `bin/<tool>` on POSIX and `bin/<tool>.exe` on Windows. A script launcher (`.cmd`, `.bat`, `.ps1`) is nonconforming because the shell re-parses arguments and breaks the direct-argv contract. A Python launcher locates its bundled runtime relative to its installation. A compiled executable uses only supported OS libraries or dependencies carried in the archive. |
| `manifest.json` | Required | Static UTF-8 JSON discovery metadata. A consumer can inspect it without running any shipped code. The discovery rules below govern its identity and scope. |
| `SHA256SUMS` | Required | Full, ordered inventory of every other shipped file. Format and verification are defined below. |
| `LICENSE` | Required slot | Owner-selected terms for material the owner may license. Providing the slot selects no terms. |
| `SKILL.md` | Optional, only after qualification | Thin Agent Skill for implemented, verified CLI operations. The release drift check must fail if any documented operation, flag, example or output claim disagrees with the CLI shipped in that release. Exercise the invocations and compare their documented behavior. |
| `THIRD_PARTY_NOTICES/` | Required whenever bundling third-party runtimes, wheels or binaries | Ship the applicable notices from the per-source rights and redistribution inventory. Include licenses, attributions and other materials required by that inventory. An empty directory cannot meet this requirement. FQ-012 retains owner/legal review. |
| `SBOM.spdx.json` | Optional | SPDX JSON software bill of materials for the shipped components. |
| `lib/`, `runtime/` | Optional | Private payloads such as locked wheels, native helpers and the relocatable Python interpreter. Inventory every shipped file below either directory. Keep implementation details behind the public executable. |

Compiled releases supply the qualified self-contained native target. Python releases assemble the runtime, locked wheels and required native tools at build time. Qualify relocation and run the baseline CLI on a clean supported host offline. Homebrew and pinned OCI distribution follow their owner-approved release paths. Public names still require FQ-004 review. [DEC-0008](../../../.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md) · [DEC-0009 FQ-012](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md)

### Inventory and archive authentication

Each `SHA256SUMS` record is exactly 64 lowercase hexadecimal digits for the SHA-256 of the file's raw bytes, two ASCII spaces, the POSIX relative pathname, and one LF. Use UTF-8 without a BOM, one record per file, no comments, leading `./`, digest markers or blank lines. Sort by the unsigned UTF-8 bytes of the **pathname**, in ascending order. Exclude only `SHA256SUMS` itself. Directory entries have no digest record. Checksums cover the executable, metadata, skill, license, notices, SBOM and private payloads when present.

Use an independently obtained verifier. Enumerate actual archive members before using their paths. Use relative POSIX pathnames. Reject absolute paths, backslashes, a leading `-`, leading or trailing spaces, control characters, and `.`, `..` or empty segments (including `//`). Apply the pathname rules to archive members and inventory paths. Reject duplicate members, file/directory collisions and names that alias on the target filesystem. Admit only regular files and directories. Reject symlinks, hardlinks, special files and set-id mode bits (setuid or setgid) on any file or directory. Compare the set of actual regular file paths minus `SHA256SUMS` with the inventory's path set for exact equality. Reject a duplicate, out-of-order, malformed, missing or extra record, **any extra unlisted file**, or any digest mismatch. Hash every member's bytes. Checking only listed paths would leave a bundled helper outside the check.

When the owner's distribution policy requires authentication, verify a detached archive signature or attestation against a root supplied independently of the archive **before executing any archive contents**, including the CLI, interpreter, install hook or verifier. Bind the expected release identity and the digest of the final archive or its complete inventory. For an authenticated inventory, compare its authenticated bytes/digest with the supplied inventory and enforce exact file-set and digest equality before use. An unsigned checksum list alone permits replacement of both files and digests. Signature material can travel alongside the archive. A missing, invalid or untrusted required signature stops use.

Distribution authentication identifies the admitted release artifact and signer. A capability result has its own subject, provenance and consumer-selected trust policy under FQ-005. Authenticating a release, reading its manifest or validating an optional offline license grants no result trust or execution permission. [DEC-0009 FQ-005](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md) · [Offline license mechanism](./offline-license-verifier-spec.md)

## Baseline commands

Use direct argv, noninteractive by default. None of the commands requires stdin, a terminal, network, an account or an Agent Skill. For a structured request, output one complete UTF-8 JSON value and a trailing LF on stdout. Keep progress, logs, warnings and operational errors on stderr. When a command cannot produce its requested value, leave stdout empty. Preserve the distinct native semantics and exit conventions of other capability operations. [CLI conventions](../../../standalone-capability-family-packet-v1/spec/interface-conventions.md#cli)

### `--version` and `--version --json`

`--version` prints `<tool> <version>` and LF. `--version --json` emits an object with string fields `tool` and `version`, and optionally a string `build` containing a release-fixed build identifier. Use the release manifest's exact version string. For the same artifact, output is deterministic across locations, clocks and invocations.

### `doctor --json`

Diagnose the current offline environment, bundle integrity/availability and dependency compatibility with read-only checks. Identify the affected dependency and compatible version or artifact in a bounded diagnostic. Never install, download, repair, update or run a package manager. The ability of an unsigned local bundle to report its own health provides no archive authentication. [INV-007](../../../standalone-capability-family-packet-v1/spec/family-invariants.md#inv-007--no-hidden-installation)

| Field | Required value |
| --- | --- |
| `schema_version` | `"plectarium.doctor.v1"` |
| `tool`, `version` | CLI name and release version, each a string, as in `--version --json`. |
| `status` | Exactly `ok`, `degraded` or `error`. The worst check determines the overall status, ordered `ok < degraded < error`. |
| `offline` | JSON `true`. This records that the diagnostic ran offline. |
| `checks` | Nonempty array of objects with string `id`, `status` and `detail` members. IDs are unique and sorted by ASCII bytes. Check status uses the same three literals. Explain any missing or incompatible component in `detail`. |

Emit exactly these six top-level fields. Use `degraded` for an unavailable optional feature and `error` for an unmet required dependency. A completed diagnostic emits a report even when status is `error`. Release qualification on a clean supported host requires `status: "ok"` (exit `0`).

```json
{"schema_version":"plectarium.doctor.v1","tool":"fixture-tool","version":"1.0.0","status":"error","offline":true,"checks":[{"id":"runtime","status":"error","detail":"Required bundled interpreter is missing."}]}
```

### `discover --json`

Allow static consumers to read `manifest.json` with execution disabled. When the caller has independently authorized running the CLI, `discover --json` emits the same JSON object as the shipped manifest, including its version, operations, namespace and explicit non-authority disclaimer. Compare the two parsed objects during release qualification. Reading the manifest must have no side effects. Do not probe dependencies, execute plugins, inspect a project or install anything to discover capabilities.

- **Family scope.** A release using the packet's `standalone-capability-manifest.v0` must satisfy its full schema, including `status: "PROVISIONAL"`, `family_id: "standalone-capability-family"`, descriptive `capability_id`, release `version` and `operations`. The disclaimer below MUST appear verbatim as one string in the existing `limitations` array. Adding a new top-level disclaimer field would violate the closed schema. Consumers compare the full family/capability/version tuple. [Provisional manifest](../../../standalone-capability-family-packet-v1/spec/provisional-manifest.md) · [Manifest schema](../../../standalone-capability-family-packet-v1/spec/schemas/standalone-capability-manifest.v0.schema.json)
- **Ecosystem scope.** A capability outside that family uses its owner's schema/version and an explicit `ecosystem` namespace alongside `capability_id`, `version` and `operations`. The disclaimer below MUST appear verbatim in the owner-declared metadata. Keep the family namespace and provisional family schema identifier reserved for releases that meet their existing boundary. Sharing this archive layout establishes no family admission.
- **Disclaimer text.** “Discovery describes the release. It grants no trust, installation, adoption, compatibility, permission acceptance or execution authority.” Character names, executable names and repository names cannot substitute for the machine identity tuple.

### Baseline exit codes

These codes apply to the commands above. For identical inputs and local conditions, every tier returns the same result.

| Exit | Meaning | stdout |
| --- | --- | --- |
| `0` | Version or discovery succeeded, or doctor completed with `status: "ok"`. | Requested output. |
| `1` | Doctor completed with `status: "degraded"` or `"error"`. | Full JSON report. |
| `2` | Invalid argv, unsupported command or invalid option combination. | Empty. Explain usage on stderr. |
| `3` | The command could not produce its requested value, for example an unreadable/malformed manifest during discovery. | Empty. Explain the failure on stderr. |

On a clean supported host, qualify the unpacked release offline. Validate and retain the parsed static `manifest.json` before executing any shipped code. Check all five invocations with direct argv.

| Probe | Required result |
| --- | --- |
| `--version` | Exit `0` and the exact tool and manifest version on one line. |
| `--version --json` | Exit `0` and a version object consistent with the text output. |
| `doctor --json` | Exit `0`, exactly the six fields above, overall status `ok` and a nonempty `checks` array with unique IDs in ascending ASCII byte order. |
| `discover --json` | Exit `0` and a parsed object equal to the complete manifest validated before execution. |
| An unrecognized option | Exit `2`, empty stdout and a usage diagnostic on stderr. |

## Release workflow references

Use the appropriate build-time template at an exact pin. The independent capability owner controls release execution, authentication policy and publishing authority.

- [Packaging and release guide](./README.md)
- [Template A for compiled releases](./templates/template-a-compiled-release.yml)
- [Template B for Python bundles](./templates/template-b-python-bundle-release.yml)
- [Release archive verifier](./templates/verify-release-archive.sh)
