# Packaging and release

This directory is the family's release engineering kit. It holds one archive and CLI contract, an optional post-quantum (`ML-DSA-87` / FIPS 204) offline license verifier, two reusable release workflows, and the draft formula, image and verification files those workflows use. A capability owner copies what it needs at one exact commit and stays independent of every other repository afterwards. [Interface, language and packaging guidelines](../interface-language-and-packaging-guidelines.md) · [DEC-0014](../../../.agent/decisions/DEC-0014-cli-first-language-tiers-and-packaging.md) · [DEC-0015](../../../.agent/decisions/DEC-0015-release-templates-archive-contract-and-license-verifier.md) · [DEC-0016](../../../.agent/decisions/DEC-0016-post-quantum-cryptography-transition.md)

> **Authority & Gate Boundary**
>
> Everything here is a local family engineering template or specification under [DEC-0014](../../../.agent/decisions/DEC-0014-cli-first-language-tiers-and-packaging.md). It guides capability owners. It carries no release authority.
>
> - It modifies zero bytes, schemas or pins of `standalone-capability-family-packet-v1/`.
> - The [shared SDK/framework policy](../../../standalone-capability-family-packet-v1/docs/future-shared-sdk-policy.md) stays **Deferred**. Nothing here is a shared runtime; each repository vendors its own copy.
> - It selects no license. Every `LICENSE` and SPDX slot stays unfilled until the owner and a qualified legal/IP reviewer decide ([DEC-0009](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md) FQ-012).
> - It provisions no signing root and no key. The signing hook runs only a command and a key reference that the owner supplies ([DEC-0009](../../../.agent/decisions/DEC-0009-trust-production-and-licensing-gates.md) FQ-005).
> - It reserves no public namespace, tap or registry. `plectarium/tap` and every image reference are intended names only ([DEC-0008](../../../.agent/decisions/DEC-0008-independent-interfaces-and-language-policy.md) FQ-004).
> - It authorizes no external publication. Signing, pushing and publishing are off by default. Turning one on is the owner's explicit decision for that release.

## Index

| File | Use it for |
| --- | --- |
| [Archive and CLI contract](./archive-and-cli-contract.md) | The archive layout, the `SHA256SUMS` format and the baseline commands that every release exposes. Both templates build to it. |
| [Offline license verifier specification](./offline-license-verifier-spec.md) | An optional mechanism that checks a signed grant offline. Independent of the release templates. |
| [License verifier vectors](./license-verifier-vectors/README.md) | Public test fixtures and a runner for that verifier. |
| [Template A: compiled release](./templates/template-a-compiled-release.yml) | Reusable workflow for one self-contained Rust or Go executable per platform. |
| [Template B: bundled Python release](./templates/template-b-python-bundle-release.yml) | Reusable workflow for a relocatable bundle of a pinned interpreter, locked wheels and native tools. |
| [Homebrew formula, compiled](./templates/homebrew-formula-compiled.rb.tmpl) | Draft formula that Template A renders. |
| [Homebrew formula, Python](./templates/homebrew-formula-python.rb.tmpl) | Draft formula that Template B renders. Its `depends_on` slot is for optional external tools only; the archive keeps every tool it needs. |
| [Containerfile, compiled](./templates/Containerfile.compiled.tmpl) | Image for a Template A archive on a digest-pinned base. The build fails unless the archive has the digest that `ARCHIVES.sha256` records. |
| [Containerfile, Python](./templates/Containerfile.python.tmpl) | Image for a Template B archive on a digest-pinned glibc base, with the same digest check. |
| [Release archive verifier](./templates/verify-release-archive.sh) | Portable POSIX script that verifies an archive without a network call. Both workflows, both Containerfiles and any consumer run it. |

## Quick start: choose a template

DEC-0014 prefers Rust for new compiled work, retains Go where it is already in use, and admits Python where domain libraries justify it. The template follows from that choice.

| | Template A | Template B |
| --- | --- | --- |
| Implementation | Rust, or Go | Python, published `requires-python` `>=3.12,<3.15` |
| Choose it when | The capability can be one native executable. This is the default. | The capability needs Python domain libraries that a compiled port cannot reasonably replace. |
| The user installs | Nothing | Nothing. No Python, pyenv, virtual environment or system tool. |
| The archive carries | `bin/<tool>` linked statically (Linux, musl or `CGO_ENABLED=0`) or against OS libraries only (macOS; Windows with a static C runtime) | `bin/<tool>` launcher, `runtime/python/`, `runtime/site-packages/`, optional `runtime/native/` |
| The owner commits | `Cargo.lock` and a toolchain pin, or `go.mod` and `go.sum` | `pyproject.toml`, a hash-pinned runtime lock, a hash-pinned build lock, and a bundle lock of SHA-256-pinned interpreter and native archives |
| `THIRD_PARTY_NOTICES/` | Required unless the owner declares `bundles_third_party_code: false` | Always required. The run stops before any download when it is missing or empty. |
| Linux hosts | Any (static executable) | glibc only. A musl host such as Alpine is not served. |
| Platforms | `macos-arm64`, `macos-x86_64`, `linux-x86_64`, `linux-arm64`, `windows-x86_64` | `macos-arm64`, `macos-x86_64`, `linux-x86_64`, `linux-arm64` |
| Windows | `bin/<tool>.exe` | Not built. Preflight rejects `windows-x86_64` (see Known limits). |

Template A builds five platforms by default. Template B builds the four POSIX platforms and stops at preflight when `platforms` names `windows-x86_64`: the archive contract names `bin/<tool>.exe` on Windows, a `.cmd` batch launcher lets `cmd.exe` re-read the arguments and so breaks the direct-argv contract, and Template B generates no native launcher. Both templates name each archive `<tool>-<version>-<platform>.tar.gz` and produce the same outer layout. A capability that fits neither tier takes that question to its owner; these templates do not stretch to cover it.

## Exact pinning and consumption model

GitHub cannot call a workflow that lives under `docs/`, and no capability release may depend on another repository at run time. A capability therefore vendors its copy from one family commit and records that pin.

1. Pick a family commit. Its full 40-character SHA becomes the `templates_source_commit` input.
2. Copy the workflow to `.github/workflows/` and the support files it reads to `.github/packaging/` (the default `templates_dir`). Template A reads `verify-release-archive.sh`, `homebrew-formula-compiled.rb.tmpl` and `Containerfile.compiled.tmpl`. Template B reads `verify-release-archive.sh`, `homebrew-formula-python.rb.tmpl` and `Containerfile.python.tmpl`. The formula and Containerfile are needed only when those outputs are requested.
3. Record the digests. The record for the workflow copy itself is required, named by its path as seen from `templates_dir`:

   ```sh
   cd .github/packaging
   sha256sum verify-release-archive.sh homebrew-formula-compiled.rb.tmpl \
     Containerfile.compiled.tmpl ../workflows/template-a-compiled-release.yml > TEMPLATES.sha256
   ```

   For Template B the files are `verify-release-archive.sh`, `homebrew-formula-python.rb.tmpl`, `Containerfile.python.tmpl` and `../workflows/template-b-python-bundle-release.yml`. A workflow stored elsewhere is named by the `workflow_path` input.

4. Check the recorded digests against the family repository at exactly that commit. `TEMPLATES.sha256` proves on every run that the copies have not changed since they were vendored. It cannot prove that they were the family's files to begin with. Prove that once, when vendoring, and again in review of the vendoring commit. In a checkout of the family repository:

   ```sh
   commit=<40-character family commit>
   dir=docs/development/packaging-and-release/templates
   for file in verify-release-archive.sh homebrew-formula-compiled.rb.tmpl \
     Containerfile.compiled.tmpl template-a-compiled-release.yml; do
     printf '%s  %s\n' "$(git show "$commit:$dir/$file" | sha256sum | cut -c1-64)" "$file"
   done
   ```

   Each digest printed must equal the digest that `TEMPLATES.sha256` records for the copy of that file. The workflow's record carries the path `../workflows/template-a-compiled-release.yml`.

5. Call the vendored workflow from the capability's own release workflow.

   ```yaml
   permissions:
     contents: read
   jobs:
     release:
       uses: ./.github/workflows/template-a-compiled-release.yml
       with:
         tool_name: example-tool
         language: rust
         version: 1.2.3
         bin_path: .
         manifest_path: packaging/manifest.json
         license_path: LICENSE
         third_party_notices_dir: packaging/THIRD_PARTY_NOTICES
         templates_source_commit: <40-character family commit>
   ```

Every run checks `TEMPLATES.sha256` before anything is built and stops on any difference. It also stops when the record for the executing workflow file is missing, so the workflow that runs is under the same pin as the files it reads. Where the server reports which workflow file, repository and commit define the job, they must be `workflow_path`, the calling repository and the built commit; where it does not, the run says so and checks the owner-declared `workflow_path`. The all-zero example commit is refused. A capability moves to a newer template only through its own commit, which replaces the copies and the record together.

Publishing and signing are disabled by default:

- `sign_archive`, `publish_release` and `push_oci_image` default to `false`. `release_draft` defaults to `true`.
- The workflow and every job hold `contents: read` and nothing else. No job requests a write scope or an OIDC token.
- Each external effect needs its boolean input and an owner-passed secret (`signing_key_ref`, `release_token`, `oci_registry_token`). Do not pass `secrets: inherit`.
- **Release events are an allowlist.** The jobs that sign, push an image, create the image index or publish a release run only for `workflow_dispatch`, a tag push (`refs/tags/...`) and `release`, and only when the event carries no pull request. Every other event builds and verifies and nothing more: `pull_request`, `pull_request_target`, `issue_comment` (whose payload has no pull request object, which is why a negative check alone is not enough), `workflow_run`, `schedule`, `merge_group` and a branch push. Each privileged job repeats the allowlist in its `if:` and again in shell.
- **The tag must point at the built commit.** Neither workflow creates a tag. The release gate reads the release tag from the remote and stops unless its peeled commit equals the commit the run built. The publish job repeats that check immediately before `gh release create --verify-tag` and once more after it. A run started from a tag must be started from the release tag.
- **Signing comes before any publication.** With `sign_archive: true` no image is pushed and no release is created until the signing job has succeeded. The job fails closed without the `signing_key_ref` secret. After the owner's `sign_command` it runs the owner's `sign_verify_command` without the secret. That command must accept the signature for exactly this repository, tool, version and commit and for the exact bytes of `ARCHIVES.sha256`, and it must fail when the job repeats it with an altered commit and with an altered `ARCHIVES.sha256`. A signing request without `sign_verify_command` stops at preflight. The identity record `RELEASE-IDENTITY.txt` is published next to the signature.
- **The release set is fixed by digest.** Each platform's archive is one artifact, downloaded by its exact name into its own directory. No job uses a name pattern or merges artifacts. A platform enters `ARCHIVES.sha256` only with a verification receipt whose digest matches the file, and every later job re-checks the files against the SHA-256 of `ARCHIVES.sha256`.
- Release inputs (manifest, `LICENSE`, `SKILL.md`, notices, Template B's lockfiles and the vendored templates) are read from the checkout without following a symbolic link, and list inputs are split into arrays whose elements are each checked against an allowlist. No build cache is read or written.
- Every `uses:` is pinned to a full commit SHA. The owner audits those SHAs in the consuming repository before first use and at each template update; the header of each workflow lists them.

A run with the defaults is a dry run. It builds, assembles and verifies, then uploads the archives, the draft formula and the image as workflow artifacts.

## Clean-host verification and offline evidence

`templates/verify-release-archive.sh` needs a POSIX shell, `awk`, `od`, `tar` and `sha256sum` or `shasum`. It needs no Python, `jq` or `iconv`, and it makes no network call.

Before it unpacks an archive it reads the typed member list and stops on any `tar` error or warning. It refuses a link, a special file, a set-id bit, a `.` or `..` component, a repeated slash, a control character, a backslash, a leading `-`, a leading or trailing space, a repeated name and names that differ only by case. It then checks the closed layout, the notices and skill rules, strict UTF-8, the identity members of `manifest.json` (and the status and disclaimer of a provisional family manifest), and `SHA256SUMS`: strict format, a complete inventory in both directions that also equals the archive's member list, and every digest.

With `--run-cli` it runs the baseline CLI from an empty directory under `env -i PATH=/usr/bin:/bin` with a temporary `HOME`:

1. `--version`, which must print `<tool> <version>` and agree with `--expect-version` and `manifest.json`.
2. `--version --json`.
3. `doctor --json`: the six top-level members, `status` `ok`, `offline` `true`, and a non-empty, ordered list of passing checks.
4. `discover --json`, run **once**. The captured output is compared, as canonical JSON, with the shipped `manifest.json`. Neither workflow repeats that comparison.
5. One invalid-argument probe, which must exit 2 with empty standard output and a non-empty usage diagnostic on stderr.

It then confirms that the install tree is unchanged: the same entries, types, modes and link counts (no symlinks, special files, set-id bits or hard links), a byte-identical `SHA256SUMS`, and every file digest checked against the copy of `SHA256SUMS` taken before the run.

Authenticate first. Check the archive against the publisher's digest list, and against the archive signature when the owner publishes one, before unpacking or running anything. Bind the check to the one archive in hand: exactly one `ARCHIVES.sha256` record may name it, and only that record is used.

```sh
archive=<tool>-<version>-<platform>.tar.gz

want=$(awk -v name="$archive" '
  substr($0, 65, 2) == "  " && substr($0, 67) == name { digest = substr($0, 1, 64); n++ }
  END { if (n != 1) exit 1; print digest }' ARCHIVES.sha256) ||
  { echo "ARCHIVES.sha256 must hold exactly one record for $archive" >&2; exit 1; }
got=$(sha256sum < "$archive" | cut -c1-64)     # without sha256sum: shasum -a 256 < "$archive" | cut -c1-64
[ "$got" = "$want" ] || { echo "$archive does not match its ARCHIVES.sha256 record" >&2; exit 1; }

env -i PATH=/usr/bin:/bin HOME="$(mktemp -d)" \
  sh verify-release-archive.sh --tool <tool> \
    --archive "$archive" \
    --run-cli --expect-version <version>
```

Add `--require-notices` for any Template B archive and `--require-skill` when the release ships `SKILL.md`. Use `--dir <unpacked-dir>` in place of `--archive` for an unpacked tree; the directory itself must not be a symbolic link. The script exits 0 when verified, 1 on a failed check, 2 on a usage error and 3 when a host utility is missing.

### What counts as offline evidence

The verifier denies no network access. `--run-cli` removes environment variables and `PATH` entries, and nothing else. Two kinds of run therefore mean different things:

| Run | What it shows | Offline evidence |
| --- | --- | --- |
| Clean-`PATH` host smoke test: the command above on a fresh native runner. Every platform gets one. | The archive is complete and the baseline CLI answers without the build environment. | **No.** The network stays reachable. A hosted macOS or Ubuntu runner also keeps a `python3` in `/usr/bin`, so this run cannot show a host without Python. |
| Network-denied container qualification: the same verifier in a container with `--network none`, a read-only root and, for Template B, no Python. Linux legs run it when `clean_host_image` is set. | The same, with no network to reach. | **Yes**, for that Linux platform. |

```sh
docker run --rm --network none --read-only --cap-drop ALL --security-opt no-new-privileges \
  --user 65532:65532 --tmpfs /tmp:rw,exec,nosuid,nodev,mode=1777 --env TMPDIR=/tmp --env HOME=/tmp \
  --volume "$PWD/<archive>:/in/<archive>:ro" \
  --volume "$PWD/verify-release-archive.sh:/in/verify-release-archive.sh:ro" \
  <glibc-image>@sha256:<digest> \
  sh /in/verify-release-archive.sh --tool <tool> --archive /in/<archive> --require-notices --run-cli
```

Each verification leg records which of the two ran in its receipt and names it in the run summary. The workflow output `network_denied_verification` is `all`, `partial` or `none`. With `require_network_denied_verify: true` a run fails closed unless every planned platform passed the container qualification. That needs `clean_host_image` and Linux platforms only: these templates have no network-denied environment on macOS or Windows runners, so the plan stops when one is listed.

Both workflows run the static checks when an archive is assembled and the full check on a fresh native runner for each platform. The skill drift check runs on every platform, against that platform's shipped entry point and `SKILL.md`. Nothing is signed, pushed or published unless every planned platform passes and records its receipt.

## Gates that stop a run

| Gate | Stops when |
| --- | --- |
| Template pin | A vendored file differs from `TEMPLATES.sha256`; the record for the executing workflow file is missing; the server reports that the job runs from another file, repository or commit; or the commit input is missing, short or all zeros. |
| Inputs | A list input holds an element outside its allowlist: a platform that is not on the list, an apt package or Homebrew formula that is not a plain name, a Cargo flag that is not allowlisted, or a Go linker setting that is not `-X importpath.name=value`. |
| Release inputs from the checkout | A manifest, `LICENSE`, `SKILL.md`, notices or Template B lockfile path is, or passes through, a symbolic link; the notices tree holds a link or a special file; or a name holds a control character, a backslash, a leading `-` or a leading or trailing space. |
| License slot | `license_path` is missing or empty. The slot is required; the template fills in nothing. |
| Third-party notices (FQ-012) | Template B: the notices directory is missing or holds no non-empty file, checked before any download and again at assembly. Template A: the same, unless the owner declares that no third-party code is linked in. The gate proves presence only. Completeness is the owner's rights inventory and legal/IP review. |
| Skill | `skill_path` is set without a drift check command, or the drift check does not pass on every planned platform. |
| Platforms (Template B) | `platforms` names `windows-x86_64`. A Windows Python bundle needs a qualified native `.exe` launcher. |
| Interpreter range (Template B) | `requires-python` differs from the owner-qualified range, pins a single version such as `==3.14.0`, reaches outside 3.12 to 3.14, or excludes the bundled interpreter. The two owner exceptions are explicit inputs. |
| Locks and inputs (Template B) | A lock entry is not `name==version` with a SHA-256 hash; a downloaded input differs from its pinned digest; or the bundled packages do not satisfy each other. |
| Input archives (Template B) | An interpreter or native archive holds an absolute name, a `..` component, a device, FIFO or other special member, a repeated name, names that differ only by case, a member under a non-directory, or a hard or symbolic link that leaves the archive or loops; or two native inputs provide the same path. The archives are inspected by the runner's `python3` before anything from them runs, and each is unpacked into its own directory as regular files only. |
| Linkage | A Linux executable is not static; a macOS executable links a library that does not ship with macOS; or a bundled native tool loads a library from outside the bundle and the OS. The audit fails closed: an inspection tool that fails, output it cannot read, or an `@loader_path`, `@executable_path`, `@rpath` or `$ORIGIN` reference that resolves to no file in the staged bundle stops the build. |
| Archive verification | Any verifier check fails, statically at assembly or with the CLI on the clean host, including a `discover --json` that differs from the shipped `manifest.json`. |
| Release set | A platform's artifact holds anything but its one expected archive; a planned platform has no verification receipt; an archive's digest differs from its receipt or from the digest its build leg recorded; or a later job finds an extra, missing or altered file. |
| Offline evidence | `require_network_denied_verify` is set and a planned platform has no network-denied qualification. |
| Release events | The event is not `workflow_dispatch`, a tag push or `release`, or it carries a pull request. Signing and every publication step are then skipped whatever the inputs say. |
| Tag and commit | The release tag is absent from the remote on any signing, push or release run, or it points at a commit other than the one the run built. |
| Signing | `sign_archive` is set without `sign_command`, `sign_verify_command` or the `signing_key_ref` secret; the hook changes an input or writes no signature; or `sign_verify_command` rejects the true identity or accepts an altered commit or an altered `ARCHIVES.sha256`. OCI image builds, pushes and publication all wait for `sign` when signing is enabled. |
| License identifier | `license_spdx`, when non-empty, is not a recognized canonical single SPDX identifier (or `LicenseRef-<id>`), covering both Homebrew formula rendering and OCI `org.opencontainers.image.licenses`. A compound expression (`AND`, `OR`, `WITH`) needs Homebrew's Ruby DSL (`any_of:`, `all_of:`, `with:`), which the owner writes by hand. An empty `license_spdx` renders no formula `license` line and an empty OCI label. |
| Image build | `ARCHIVES.sha256` in the build context does not hold exactly one record matching `ARCHIVE_SHA256` for `<tool>-<version>-<platform>.tar.gz`, the archive's bytes differ from that digest, or its manifest carries another version. |
| External effects | A missing boolean input or a missing owner secret. Signing and publishing then do not run. |

## Verification status and known limits

Status on 2026-12-03, for the files as they stand after the REV-0015 Part A remediation. Nothing below is a hosted GitHub Actions run, and every tool that was built, bundled or installed was a fixture.

Checked statically:

- Both workflows parse as YAML, hold no `${{ }}` expression inside a `run:` block, and every `run:` block passes `bash -n` under bash 3.2 and bash 5.3.
- The verifier passes `sh -n` and `dash -n`.

Executed locally with no network:

- **Verifier.** Its positive and adversarial suite, under nine shell and utility combinations: macOS `sh`, `dash`, `ksh`, `zsh` in `sh` emulation and bash 5 (bsdtar); Debian `dash` and bash and Ubuntu `dash` (GNU tar, mawk); Alpine BusyBox `ash`, `tar` and `awk`. One case cannot be built on a case-insensitive macOS volume and is skipped there.
- **Template B.** The `run:` blocks were taken from the workflow file and run in order under a stand-in for the runner: preflight; the release gate against a local Git remote; the input step with a stand-in for `curl`, under bash 3.2; the input inspection script against 41 good and hostile archives under Python 3.9, 3.13 and 3.14; the native audit against Mach-O files built for the purpose and ELF files written for the purpose, with real system binaries cross-checked against `ldd`; the interpreter and lock checks; assembly, the archive writer (byte-identical on a second run) and static verification under bash 3.2; host verification of all four archives; the network-denied container qualification of both Linux archives; receipts; collection; the signing job with a toy signer and both negative controls; formula rendering; and publication with a stand-in for `gh`. The bundled "interpreter" in these runs was a shell script.
- **Template A.** Preflight; the build legs' input handling with stand-ins for `apt-get`, `rustup`, `cargo` and `go`; the macOS linkage audit against real Mach-O files; assembly in a Debian container with GNU tar (byte-identical on a second run; `jq` was a three-expression stand-in there); verification, qualification, signing, formula rendering and publication as for Template B.
- **Negative cases.** The gates in the table above were driven to failure at least once, except two that need a real build (Template A's Linux static-link check and Template B's package consistency check). Among the cases: a Windows platform in Template B, list-input injection, a missing workflow record, an event outside the allowlist, a moved or missing tag, a foreign file in a platform artifact, a missing or mismatched receipt, a missing signing secret, and a verification command that binds nothing or only the commit.
- **Images.** Both Containerfiles were built with `docker build --network=none` on digest-pinned local bases and exercised by the workflow step as `65532:65532` on a read-only root with no network. Each build refused a missing or wrong `ARCHIVE_SHA256` and a wrong `VERSION`. The push and index steps ran against a stand-in for `docker`.
- **Formulas.** Both drafts were rendered by the workflow steps and passed `ruby -c`. `install` was run against a stand-in for Homebrew's `Formula` class, in Ruby 2.6, on real unpacked archives, with good and hostile trees.

Not exercised:

- A hosted GitHub Actions run of either workflow. Job-level `if:` conditions, matrix job outputs, artifact upload and download, secret handling and the `job.workflow_*` context values are therefore unverified in place.
- Any Windows leg, and the macOS x86_64 runner.
- A real compiler run (`rustup`, `cargo`, `go`) and `apt-get`.
- A real python-build-standalone archive, a public package index, the wheel build and install steps and the step that makes the bundle relocatable, and real native tools. The exclusion of `python/share/terminfo` rests on that project's published layout, not on an archive inspected here.
- `brew` installation of a rendered formula, and Homebrew's own Ruby.
- A real signer, any registry push and any release creation.
- The action commit SHAs were not read again from upstream on this date.

An owner adopting a template should expect to fix runner-specific details in a first dry run.

Known limits and open decisions:

- **Windows Python bundles are not built.** Template B rejects `windows-x86_64` at preflight, and the verifier accepts no batch launcher. A Windows Python bundle needs a qualified native `bin/<tool>.exe` launcher that starts the bundled interpreter with the caller's argument vector unchanged. That launcher is deferred; until an owner supplies and qualifies one, a Python capability ships for the four POSIX platforms.
- **Offline evidence is Linux-only.** Only the network-denied container qualification denies network access. macOS and Windows legs are clean-`PATH` host smoke tests, and `require_network_denied_verify` cannot be met for them.
- **Signing is an owner hook.** The hook authenticates the release artifact for distribution. It is not capability-result trust (FQ-005), and it needs an owner-supplied command, verification command and key reference. Per [DEC-0016](../../../.agent/decisions/DEC-0016-post-quantum-cryptography-transition.md) (CNSA 2.0), owner signing hooks opened under FQ-005 should target **ML-DSA-87** (FIPS 204), **SLH-DSA** (FIPS 205), or **LMS/XMSS** (SP 800-208), layering platform-mandated classical OS/Sigstore signatures strictly for platform compatibility. The two negative controls show that the verification command reacts to the commit and to the digest list. They do not show that the scheme is cryptographically sound; that is the owner's review. Keyless schemes need permissions these templates never request. macOS notarization is not covered.
- **The tag check is a point-in-time check.** A tag can still be moved after a release is published. Protect release tags in the repository settings.
- **The template pin proves no drift, not origin.** `TEMPLATES.sha256` is written by the capability owner. Its digests are the family's only if the vendoring-time check above was done. A server that does not report the executing workflow file leaves `workflow_path` as the owner's declaration.
- **The native audit reads load commands.** It does not start the tools and cannot see a library that a tool opens by name at run time. The verification legs are what run the tools.
- **Homebrew.** A rendered formula is a draft artifact. `install` checks the unpacked archive against its `SHA256SUMS` before anything is moved. Homebrew may rewrite library install names inside a keg afterwards, so never verify an installed keg. `depends_on` is for optional external tools only; the archive keeps every tool it needs. A compound license needs a hand-written stanza. A private repository needs authenticated download URLs.
- **Bundle size and start-up.** Links inside an interpreter or native archive become copies, because an archive holds regular files only. No bytecode is shipped, so each start compiles the modules it imports. The interpreter's own terminfo database is not bundled; a tool that uses curses reads the host's.
- **Names that differ only by case are refused everywhere:** in input archives, in the archive writer and in the verifier. A bundle input that needs two such paths cannot be shipped by these templates.
- **Native tool terms.** Bundling a native tool redistributes it. Some carry copyleft terms and source obligations, Poppler among them. That is an FQ-012 question for the owner, not a packaging detail.
- **Runner images drift.** Runner labels are inputs. Confirm that each label still exists and still carries the tools the workflow header lists, including a `python3` of 3.8 or later on every Template B bundle runner.
