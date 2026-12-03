#!/bin/sh
# verify-release-archive.sh - offline verifier for the uniform release archive.
#
# Checks one release archive (or its unpacked directory) against the layout and
# inventory rules in ../archive-and-cli-contract.md and, on request, runs the
# baseline CLI in a stripped environment. It makes no network call, installs
# nothing and writes only inside a private temporary directory that it removes.
#
# Boundary: local family engineering tooling under DEC-0014. A PASS says that
# the files match their own SHA256SUMS, that manifest.json carries its identity
# fields and that the baseline CLI answers on this host. It does not
# authenticate the publisher, select or clear a license (DEC-0009 FQ-012) or
# confer trust in a capability result (DEC-0009 FQ-005). When the owner's policy
# requires a signature or attestation, verify it against an independently
# supplied root BEFORE using --run-cli, because --run-cli executes archive
# contents. Obtain this script from the family repository at the pinned commit,
# never from the archive under test.
#
# Offline claim: this script denies no network access. The stripped environment
# of --run-cli removes variables and PATH entries only. To qualify offline
# behaviour, run the script inside an environment that has no network, for
# example a container started with --network none.
#
# Host needs: a POSIX shell, awk, od, tar (for --archive) and sha256sum or
# shasum. No Python, jq or iconv is used.
#
# Usage:
#   verify-release-archive.sh --tool <name> (--archive <path.tar.gz> | --dir <unpacked-dir>)
#       [--require-notices] [--require-skill] [--run-cli]
#       [--expect-version <version>]
#
# Exit status: 0 verified, 1 verification failed, 2 usage error,
#              3 a required host utility is missing.

set -eu

LC_ALL=C
export LC_ALL
unset CDPATH TAR_OPTIONS GZIP
umask 077

PROG=verify-release-archive.sh
WORK=

usage() {
  cat <<'USAGE'
Usage:
  verify-release-archive.sh --tool <name> (--archive <path.tar.gz> | --dir <unpacked-dir>)
      [--require-notices] [--require-skill] [--run-cli]
      [--expect-version <version>]

  --tool <name>          Tool name; the entry point is bin/<name> or bin/<name>.exe.
  --archive <path>       A .tar.gz or .tgz release archive. Its typed member list
                         is checked before it is unpacked into a private
                         temporary directory. The payload may sit at the archive
                         root or inside exactly one top-level directory.
  --dir <path>           An already unpacked payload root (use this for other
                         archive formats after unpacking them yourself). The
                         path itself must not be a symbolic link.
  --require-notices      Fail unless THIRD_PARTY_NOTICES/ holds a non-empty file.
                         Always enforced when lib/ or runtime/ is present.
  --require-skill        Fail unless a non-empty SKILL.md is shipped.
  --run-cli              After the static checks pass, run `--version`,
                         `--version --json`, `doctor --json`, `discover --json`
                         and one invalid-argv probe with
                         env -i PATH=/usr/bin:/bin HOME=<tmp> TMPDIR=<tmp> LC_ALL=C,
                         compare the discovery output with manifest.json and
                         confirm that the install tree is unchanged.
  --expect-version <v>   Require manifest.json to state exactly this version
                         and, with --run-cli, every baseline command as well.

This script denies no network access. Run it where the network is unavailable
to qualify offline behaviour.

Exit status: 0 verified, 1 verification failed, 2 usage error,
             3 a required host utility is missing.
USAGE
}

say() { printf 'ok: %s\n' "$*"; }
note() { printf '%s: note: %s\n' "$PROG" "$*" >&2; }
fail() {
  printf '%s: FAIL: %s\n' "$PROG" "$*" >&2
  exit 1
}
die_usage() {
  printf '%s: usage error: %s\n' "$PROG" "$*" >&2
  usage >&2
  exit 2
}
need() {
  command -v "$1" >/dev/null 2>&1 || {
    printf '%s: required host utility not found: %s\n' "$PROG" "$1" >&2
    exit 3
  }
}
# Print at most 20 lines of a report file, indented, on stderr.
show() { sed -e 's/^/    /' "$1" | sed -e '20q' >&2; }

cleanup() {
  if [ -n "$WORK" ] && [ -d "$WORK" ]; then
    chmod -R u+rwx "$WORK" 2>/dev/null || :
    rm -rf "$WORK"
  fi
}
trap cleanup EXIT
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM

# --- arguments ---------------------------------------------------------------

TOOL=
ARCHIVE=
DIR=
REQUIRE_NOTICES=0
REQUIRE_SKILL=0
RUN_CLI=0
EXPECT_VERSION=

while [ $# -gt 0 ]; do
  case $1 in
    --tool)
      [ $# -ge 2 ] || die_usage "--tool needs a value"
      TOOL=$2
      shift 2
      ;;
    --tool=*)
      TOOL=${1#--tool=}
      shift
      ;;
    --archive)
      [ $# -ge 2 ] || die_usage "--archive needs a value"
      ARCHIVE=$2
      shift 2
      ;;
    --archive=*)
      ARCHIVE=${1#--archive=}
      shift
      ;;
    --dir)
      [ $# -ge 2 ] || die_usage "--dir needs a value"
      DIR=$2
      shift 2
      ;;
    --dir=*)
      DIR=${1#--dir=}
      shift
      ;;
    --expect-version)
      [ $# -ge 2 ] || die_usage "--expect-version needs a value"
      EXPECT_VERSION=$2
      shift 2
      ;;
    --expect-version=*)
      EXPECT_VERSION=${1#--expect-version=}
      shift
      ;;
    --require-notices)
      REQUIRE_NOTICES=1
      shift
      ;;
    --require-skill)
      REQUIRE_SKILL=1
      shift
      ;;
    --run-cli)
      RUN_CLI=1
      shift
      ;;
    -h | --help)
      usage
      exit 0
      ;;
    *)
      die_usage "unknown argument: $1"
      ;;
  esac
done

case $TOOL in
  '') die_usage "--tool is required" ;;
  *[!a-z0-9._-]* | [._-]*) die_usage "--tool must match [a-z0-9][a-z0-9._-]*" ;;
  *.cmd | *.bat | *.ps1 | *.exe) die_usage "--tool must be the base name without a launcher extension (.cmd, .bat, .ps1, .exe)" ;;
esac
if [ -n "$ARCHIVE" ] && [ -n "$DIR" ]; then
  die_usage "give exactly one of --archive and --dir"
fi
if [ -z "$ARCHIVE" ] && [ -z "$DIR" ]; then
  die_usage "give exactly one of --archive and --dir"
fi
case $EXPECT_VERSION in
  *[!A-Za-z0-9._+-]*) die_usage "--expect-version holds characters outside [A-Za-z0-9._+-]" ;;
esac

for _util in awk cat chmod cmp comm cp find grep ls mkdir mktemp od rm sed sort tail tr uniq wc; do
  need "$_util"
done
if command -v sha256sum >/dev/null 2>&1; then
  sha256_check() { sha256sum -c "$1"; }
elif command -v shasum >/dev/null 2>&1; then
  sha256_check() { shasum -a 256 -c "$1"; }
else
  printf '%s: required host utility not found: sha256sum or shasum\n' "$PROG" >&2
  exit 3
fi

WORK=$(mktemp -d "${TMPDIR:-/tmp}/verify-release-archive.XXXXXXXX") ||
  fail "cannot create a temporary directory under ${TMPDIR:-/tmp}"
# A set-group-ID temporary directory would hand that bit to every directory
# unpacked below it and trip the set-id check on an innocent archive.
chmod g-s "$WORK" 2>/dev/null || :

# --- byte-level text checks ----------------------------------------------------

# no_nul <file> <label>
no_nul() {
  _all=$(wc -c <"$1")
  _text=$(tr -d '\000' <"$1" | wc -c)
  [ "$((_all))" -eq "$((_text))" ] || fail "$2 contains NUL bytes"
}

# utf8_check <file> <label>: strict UTF-8 (RFC 3629). Overlong forms, surrogate
# code points, values above U+10FFFF and truncated sequences are refused. The
# bytes are read as numbers, so the result does not depend on a locale or on
# iconv.
UTF8_AWK='
{
  for (i = 1; i <= NF; i++) {
    b = $i + 0
    count++
    if (more > 0) {
      if (b < lo || b > hi) { bad = 1; exit }
      more--; lo = 128; hi = 191
      continue
    }
    if (b < 128) continue
    lo = 128; hi = 191
    if (b >= 194 && b <= 223) more = 1
    else if (b == 224) { more = 2; lo = 160 }
    else if ((b >= 225 && b <= 236) || b == 238 || b == 239) more = 2
    else if (b == 237) { more = 2; hi = 159 }
    else if (b == 240) { more = 3; lo = 144 }
    else if (b >= 241 && b <= 243) more = 3
    else if (b == 244) { more = 3; hi = 143 }
    else { bad = 1; exit }
  }
}
END {
  if (bad || more > 0) { printf "%d\n", count; exit 1 }
}
'
utf8_check() {
  od -An -v -t u1 "$1" >"$WORK/od.out" 2>"$WORK/od.err" || fail "cannot read $2"
  awk "$UTF8_AWK" "$WORK/od.out" >"$WORK/utf8.at" ||
    fail "$2 is not valid UTF-8 (invalid sequence at byte $(sed -e '1q' "$WORK/utf8.at"))"
}

# --- strict JSON validation (RFC 8259) without a JSON tool on the host --------
#
# Reads one document. Accepts exactly one JSON object. Member names are compared
# after their escapes are decoded, so "a" and "a" are the same name and a
# duplicate in any object is refused. On success it prints the canonical form of
# the object on one line: members ordered by the bytes of their decoded names,
# strings re-escaped in one way only, numbers reduced to digits and a decimal
# exponent. Two documents hold the same parsed JSON value exactly when their
# canonical forms are byte-identical. On failure it prints one diagnostic line
# and exits 1.
#
# JSON_MODE selects the checks made on the parsed object:
#   object     none beyond the syntax
#   manifest   release identity members, and the provisional family rules when
#              the manifest claims that scope; JSON_VERSION, when set, is the
#              version the manifest must state
#   version    the `--version --json` object; needs JSON_TOOL and JSON_VERSION
#   doctor     the plectarium.doctor.v1 report with status ok; needs JSON_TOOL
#              and JSON_VERSION
#   sbom       a top-level spdxVersion string; prints nothing
#
# The document is read as comma-separated records and walked with a cursor, so
# the cost stays linear on every awk (a single multi-megabyte line included).
# The caller appends one LF so that a document ending in "," keeps that comma.

JSON_AWK='
function die(msg) { printf "%s near byte %d\n", msg, off + 1; exit 1 }
function bad(msg) { printf "%s\n", msg; exit 1 }
function settle() {
  while (1) {
    if (ci <= clen) { c = substr(cur, ci, 1); return }
    if (ri < nrec) {
      if (ci == clen + 1) { c = ","; return }
      ri++; cur = rec[ri]; clen = length(cur); ci = 1
      continue
    }
    c = ""; eof = 1; return
  }
}
function adv() { off++; ci++; settle() }
function skip_ws() { while (c == " " || c == "\t" || c == "\n" || c == "\r") adv() }
function digits(  s) {
  s = ""
  while (!eof && index("0123456789", c) > 0) { s = s c; adv() }
  return s
}
function literal(word,  i, len) {
  len = length(word)
  for (i = 1; i <= len; i++) {
    if (eof || c != substr(word, i, 1)) die("unexpected character")
    adv()
  }
}
function utf8(cp) {
  if (cp < 128) return sprintf("%c", cp)
  if (cp < 2048) return sprintf("%c%c", 192 + int(cp / 64), 128 + cp % 64)
  if (cp < 65536) return sprintf("%c%c%c", 224 + int(cp / 4096), 128 + int(cp / 64) % 64, 128 + cp % 64)
  return sprintf("%c%c%c%c", 240 + int(cp / 262144), 128 + int(cp / 4096) % 64, 128 + int(cp / 64) % 64, 128 + cp % 64)
}
function canon_cp(cp) {
  if (cp < 32) return sprintf("\\u%04x", cp)
  if (cp == 34) return "\\\""
  if (cp == 92) return "\\\\"
  return utf8(cp)
}
function hex4(  i, v, h) {
  v = 0
  for (i = 1; i <= 4; i++) {
    if (eof) die("invalid unicode escape")
    h = index("0123456789abcdef", tolower(c)) - 1
    if (h < 0) die("invalid unicode escape")
    v = v * 16 + h
    adv()
  }
  return v
}
# Returns the canonical form of the string at the cursor, without its quotes.
function parse_string(  s, cp, low) {
  adv()
  s = ""
  while (1) {
    if (eof) die("unterminated string")
    if (c == "\"") { adv(); return s }
    if (c == "\\") {
      adv()
      if (eof) die("unterminated escape")
      if (c == "u") {
        adv()
        cp = hex4()
        if (cp >= 56320 && cp <= 57343) die("unpaired low surrogate escape")
        if (cp >= 55296 && cp <= 56319) {
          if (eof || c != "\\") die("unpaired high surrogate escape")
          adv()
          if (eof || c != "u") die("unpaired high surrogate escape")
          adv()
          low = hex4()
          if (low < 56320 || low > 57343) die("unpaired high surrogate escape")
          cp = 65536 + (cp - 55296) * 1024 + (low - 56320)
        }
        s = s canon_cp(cp)
      }
      else if (c == "\"") { s = s "\\\""; adv() }
      else if (c == "\\") { s = s "\\\\"; adv() }
      else if (c == "/") { s = s "/"; adv() }
      else if (c == "b") { s = s "\\u0008"; adv() }
      else if (c == "f") { s = s "\\u000c"; adv() }
      else if (c == "n") { s = s "\\u000a"; adv() }
      else if (c == "r") { s = s "\\u000d"; adv() }
      else if (c == "t") { s = s "\\u0009"; adv() }
      else die("invalid escape")
      continue
    }
    if (index(ctrl, c) > 0) die("unescaped control character in string")
    s = s c
    adv()
  }
}
# Returns the canonical form of the number at the cursor: 0, or an optional
# sign, the significant digits and a decimal exponent, so 1, 1.0 and 10e-1 agree.
function parse_number(  neg, ip, fp, ex, exneg, digs, e) {
  neg = 0; fp = ""; ex = ""; exneg = 0
  if (c == "-") { neg = 1; adv() }
  if (eof) die("truncated number")
  if (c == "0") { ip = "0"; adv() }
  else if (index("123456789", c) > 0) ip = digits()
  else die("invalid number")
  if (c == ".") {
    adv()
    fp = digits()
    if (fp == "") die("invalid fraction")
  }
  if (c == "e" || c == "E") {
    adv()
    if (c == "+") adv()
    else if (c == "-") { exneg = 1; adv() }
    ex = digits()
    if (ex == "") die("invalid exponent")
    if (length(ex) > 9) die("number exponent is out of range")
  }
  digs = ip fp
  e = (ex == "" ? 0 : (exneg ? 0 - ex : ex + 0)) - length(fp)
  sub(/^0+/, "", digs)
  if (digs == "") return "0"
  if (match(digs, /0+$/)) { e += RLENGTH; digs = substr(digs, 1, RSTART - 1) }
  return (neg ? "-" : "") digs "e" e
}
function parse_array(  id, n, kid) {
  id = ++nodes; T[id] = "a"; n = 0
  adv()
  skip_ws()
  if (c == "]") { adv(); N[id] = 0; return id }
  while (1) {
    kid = parse_value()
    n++; C[id, n] = kid
    skip_ws()
    if (eof) die("unterminated array")
    if (c == "]") { adv(); break }
    if (c != ",") die("expected comma or closing bracket")
    adv()
  }
  N[id] = n
  return id
}
function parse_object(  id, n, key, kid, i, j) {
  id = ++nodes; T[id] = "o"; n = 0
  adv()
  skip_ws()
  if (c == "}") { adv(); N[id] = 0; return id }
  while (1) {
    skip_ws()
    if (eof || c != "\"") die("expected a string member name")
    key = parse_string()
    if ((id, key) in M) die("duplicate member name (compared after decoding escapes)")
    skip_ws()
    if (eof || c != ":") die("expected colon after member name")
    adv()
    kid = parse_value()
    M[id, key] = kid
    n++; K[id, n] = key
    skip_ws()
    if (eof) die("unterminated object")
    if (c == "}") { adv(); break }
    if (c != ",") die("expected comma or closing brace")
    adv()
  }
  N[id] = n
  for (i = 2; i <= n; i++) {
    key = K[id, i]
    for (j = i - 1; j >= 1 && (K[id, j] "") > (key ""); j--) K[id, j + 1] = K[id, j]
    K[id, j + 1] = key
  }
  return id
}
function parse_value(  id) {
  if (++depth > 200) die("nesting deeper than 200 levels")
  skip_ws()
  if (eof) die("unexpected end of document")
  if (c == "{") id = parse_object()
  else if (c == "[") id = parse_array()
  else if (c == "\"") { id = ++nodes; T[id] = "s"; V[id] = parse_string() }
  else if (c == "-" || index("0123456789", c) > 0) { id = ++nodes; T[id] = "n"; V[id] = parse_number() }
  else if (c == "t") { literal("true"); id = ++nodes; T[id] = "t" }
  else if (c == "f") { literal("false"); id = ++nodes; T[id] = "f" }
  else if (c == "n") { literal("null"); id = ++nodes; T[id] = "z" }
  else die("unexpected character")
  depth--
  return id
}
function emit(id,  i, n) {
  if (T[id] == "o") {
    n = N[id]
    printf "{"
    for (i = 1; i <= n; i++) {
      if (i > 1) printf ","
      printf "\"%s\":", K[id, i]
      emit(M[id, K[id, i]])
    }
    printf "}"
  } else if (T[id] == "a") {
    n = N[id]
    printf "["
    for (i = 1; i <= n; i++) {
      if (i > 1) printf ","
      emit(C[id, i])
    }
    printf "]"
  }
  else if (T[id] == "s") printf "\"%s\"", V[id]
  else if (T[id] == "n") printf "%s", V[id]
  else if (T[id] == "t") printf "true"
  else if (T[id] == "f") printf "false"
  else printf "null"
}
# The canonical form of a plain (unescaped) value handed in by the caller.
function canon_raw(s,  i, len, ch, out) {
  out = ""; len = length(s)
  for (i = 1; i <= len; i++) {
    ch = substr(s, i, 1)
    if (ch == "\"" || ch == "\\") out = out "\\"
    out = out ch
  }
  return out
}
function member(obj, name) { return ((obj, name) in M) ? M[obj, name] : 0 }
function text(obj, name, label, may_be_empty,  k) {
  k = member(obj, name)
  if (!k) bad(label " has no \"" name "\" member")
  if (T[k] != "s") bad(label " member \"" name "\" must be a string")
  if (!may_be_empty && V[k] == "") bad(label " member \"" name "\" must not be empty")
  return V[k]
}
# Compares two canonical strings by the bytes of the strings they stand for.
function unit(s, pos,  ch, i, v) {
  ch = substr(s, pos, 1)
  if (ch != "\\") { U_chr = ch; U_ctl = -1; U_len = 1; return }
  ch = substr(s, pos + 1, 1)
  if (ch != "u") { U_chr = ch; U_ctl = -1; U_len = 2; return }
  v = 0
  for (i = 2; i <= 5; i++) v = v * 16 + index("0123456789abcdef", substr(s, pos + i, 1)) - 1
  U_chr = ""; U_ctl = v; U_len = 6
}
function compare(a, b,  i, j, la, lb, ca, cb, ka, kb) {
  i = 1; j = 1; la = length(a); lb = length(b)
  while (i <= la && j <= lb) {
    unit(a, i); ca = U_chr; ka = U_ctl; i += U_len
    unit(b, j); cb = U_chr; kb = U_ctl; j += U_len
    if (ka >= 0 || kb >= 0) {
      if (ka < 0) return 1
      if (kb < 0) return -1
      if (ka != kb) return (ka < kb ? -1 : 1)
    }
    else if (ca != cb) return ((ca "") < (cb "") ? -1 : 1)
  }
  if (i > la && j > lb) return 0
  return (i > la ? -1 : 1)
}
function has_string(id, want,  i) {
  if (T[id] == "s") return (V[id] == want)
  if (T[id] == "a") {
    for (i = 1; i <= N[id]; i++) if (has_string(C[id, i], want)) return 1
    return 0
  }
  if (T[id] == "o") {
    for (i = 1; i <= N[id]; i++) if (has_string(M[id, K[id, i]], want)) return 1
    return 0
  }
  return 0
}
function check_perm_list(pobj, name,  arr, i, j, item, seenp, pval, allowed_perm) {
  arr = member(pobj, name)
  if (!arr || T[arr] != "a") bad("manifest.json permissions member \"" name "\" must be an array")
  allowed_perm["repository_read"] = 1; allowed_perm["repository_write"] = 1
  allowed_perm["git_read"] = 1; allowed_perm["git_write"] = 1
  allowed_perm["project_execution"] = 1; allowed_perm["external_process_execution"] = 1
  allowed_perm["network"] = 1; allowed_perm["browser_execution"] = 1
  allowed_perm["infrastructure_read"] = 1; allowed_perm["infrastructure_apply"] = 1
  allowed_perm["database_read"] = 1; allowed_perm["database_write"] = 1
  allowed_perm["production_access"] = 1; allowed_perm["output_write"] = 1
  allowed_perm["cache_write"] = 1; allowed_perm["temporary_write"] = 1
  allowed_perm["credential_access"] = 1; allowed_perm["secret_access"] = 1
  allowed_perm["artifact_publish"] = 1; allowed_perm["deployment"] = 1
  allowed_perm["issue_creation"] = 1; allowed_perm["external_communication"] = 1
  for (i = 1; i <= N[arr]; i++) {
    item = C[arr, i]
    if (T[item] != "s") bad("manifest.json permissions." name "[" (i - 1) "] must be a string")
    pval = V[item]
    if (!(pval in allowed_perm)) bad("manifest.json permissions." name "[" (i - 1) "] has unsupported permission \"" pval "\"")
    if (pval in seenp) bad("manifest.json permissions." name " lists duplicate permission \"" pval "\"")
    seenp[pval] = 1
  }
}
function check_manifest(o,  k, fam, eco, sv, ver, want, i, j, found, family, wrap, pref, plat, key, allowed_fam, allowed_perm_keys, op, ok_key, preq, iface, kind, pobj, cnode, anode) {
  text(o, "capability_id", "manifest.json")
  ver = text(o, "version", "manifest.json")
  k = member(o, "operations")
  if (!k || T[k] != "a" || N[k] < 1) bad("manifest.json member \"operations\" must be a non-empty array")
  fam = member(o, "family_id"); eco = member(o, "ecosystem")
  if (!fam && !eco) bad("manifest.json names no namespace: it needs a \"family_id\" or an \"ecosystem\" member")
  if (fam) text(o, "family_id", "manifest.json")
  if (eco) text(o, "ecosystem", "manifest.json")
  want = ENVIRON["JSON_VERSION"]
  if ((want "") != "" && ver != canon_raw(want)) bad("manifest.json states another version than " want)
  wrap = ENVIRON["JSON_WRAPPER"]
  if ((wrap "") != "") {
    pref = ENVIRON["JSON_TOOL"] "-" ver "-"
    if (length(wrap) <= length(pref) || substr(wrap, 1, length(pref)) != pref) {
      bad("archive wrapper directory \"" wrap "\" must match \"<tool>-<version>-<platform>\" (expected prefix \"" pref "\")")
    }
    plat = substr(wrap, length(pref) + 1)
    if (plat !~ /^[a-z0-9][a-z0-9._-]*$/) {
      bad("archive wrapper directory \"" wrap "\" has an invalid platform suffix \"" plat "\"")
    }
  }
  sv = member(o, "schema_version")
  family = 0
  if (fam && V[fam] == FAMILY_ID) family = 1
  if (sv && T[sv] == "s" && V[sv] == FAMILY_SCHEMA) family = 1
  if (!family) {
    if (!has_string(o, canon_raw(DISCLAIMER))) bad("ecosystem manifest.json does not hold the verbatim disclaimer: " DISCLAIMER)
    return
  }
  if (!sv || T[sv] != "s" || V[sv] != FAMILY_SCHEMA) bad("manifest.json claims family_id \"" FAMILY_ID "\" without schema_version \"" FAMILY_SCHEMA "\"")
  if (!fam || V[fam] != FAMILY_ID) bad("manifest.json claims schema_version \"" FAMILY_SCHEMA "\" without family_id \"" FAMILY_ID "\"")
  if (eco) bad("a provisional family manifest is a closed schema and cannot carry an \"ecosystem\" member")
  if (text(o, "status", "manifest.json") != "PROVISIONAL") bad("a provisional family manifest must state status \"PROVISIONAL\"")
  if (V[member(o, "capability_id")] !~ /^[a-z0-9]+(-[a-z0-9]+)*$/) bad("a provisional family manifest capability_id must match ^[a-z0-9]+(-[a-z0-9]+)*$")
  text(o, "name", "manifest.json")
  if (length(text(o, "description", "manifest.json")) < 20) bad("a provisional family manifest description must be at least 20 characters")
  text(o, "completion_model", "manifest.json")
  k = member(o, "operations")
  for (i = 1; i <= N[k]; i++) {
    op = C[k, i]
    if (T[op] != "o") bad("manifest.json operations[" (i - 1) "] must be an object")
    text(op, "id", "manifest.json operations[" (i - 1) "]")
    text(op, "description", "manifest.json operations[" (i - 1) "]")
    for (j = 1; j <= N[op]; j++) {
      ok_key = K[op, j]
      if (ok_key != "id" && ok_key != "description" && ok_key != "planning_required") {
        bad("manifest.json operations[" (i - 1) "] carries unknown member \"" ok_key "\"")
      }
    }
    preq = member(op, "planning_required")
    if (preq && T[preq] != "t" && T[preq] != "f") bad("manifest.json operations[" (i - 1) "].planning_required must be a boolean")
  }
  k = member(o, "interfaces")
  if (!k || T[k] != "a" || N[k] < 1) bad("a provisional family manifest needs a non-empty \"interfaces\" array")
  for (i = 1; i <= N[k]; i++) {
    iface = C[k, i]
    if (T[iface] != "o") bad("manifest.json interfaces[" (i - 1) "] must be an object")
    kind = text(iface, "kind", "manifest.json interfaces[" (i - 1) "]")
    if (kind != "cli" && kind != "ci" && kind != "mcp" && kind != "oci" && kind != "agent_skill" && kind != "harness_adapter" && kind != "http") {
      bad("manifest.json interfaces[" (i - 1) "] has unsupported kind \"" kind "\"")
    }
  }
  k = member(o, "result_schemas")
  if (!k || T[k] != "a" || N[k] < 1) bad("a provisional family manifest needs a non-empty \"result_schemas\" array")
  for (i = 1; i <= N[k]; i++) if (T[C[k, i]] != "s" || V[C[k, i]] == "") bad("manifest.json result_schemas[" (i - 1) "] must be a non-empty string")
  pobj = member(o, "permissions")
  if (!pobj || T[pobj] != "o") bad("a provisional family manifest needs a \"permissions\" object")
  if (text(pobj, "schema_version", "manifest.json permissions") != "standalone-capability.permission-set.v0") {
    bad("manifest.json permissions.schema_version must be \"standalone-capability.permission-set.v0\"")
  }
  check_perm_list(pobj, "requested")
  check_perm_list(pobj, "accepted")
  check_perm_list(pobj, "denied")
  allowed_perm_keys["schema_version"] = 1; allowed_perm_keys["requested"] = 1
  allowed_perm_keys["accepted"] = 1; allowed_perm_keys["denied"] = 1
  allowed_perm_keys["constraints"] = 1; allowed_perm_keys["authority_effect"] = 1
  for (i = 1; i <= N[pobj]; i++) {
    if (!(K[pobj, i] in allowed_perm_keys)) bad("manifest.json permissions carries unknown member \"" K[pobj, i] "\"")
  }
  cnode = member(pobj, "constraints")
  if (cnode && T[cnode] != "o") bad("manifest.json permissions.constraints must be an object")
  anode = member(pobj, "authority_effect")
  if (anode && (T[anode] != "s" || V[anode] != "none")) bad("manifest.json permissions.authority_effect must be \"none\"")
  allowed_fam["schema_version"] = 1; allowed_fam["status"] = 1; allowed_fam["family_id"] = 1
  allowed_fam["capability_id"] = 1; allowed_fam["name"] = 1; allowed_fam["character_identity"] = 1
  allowed_fam["version"] = 1; allowed_fam["protocol_version"] = 1; allowed_fam["description"] = 1
  allowed_fam["operations"] = 1; allowed_fam["interfaces"] = 1; allowed_fam["result_schemas"] = 1
  allowed_fam["permissions"] = 1; allowed_fam["supported_subjects"] = 1; allowed_fam["supported_environments"] = 1
  allowed_fam["capability_classes"] = 1; allowed_fam["completion_model"] = 1; allowed_fam["artifact"] = 1
  allowed_fam["provenance"] = 1; allowed_fam["compatibility"] = 1; allowed_fam["limitations"] = 1
  for (i = 1; i <= N[o]; i++) {
    key = K[o, i]
    if (!(key in allowed_fam)) bad("provisional family manifest carries unknown top-level member \"" key "\"")
  }
  k = member(o, "limitations")
  if (!k || T[k] != "a") bad("a provisional family manifest needs a \"limitations\" array that holds the non-authority disclaimer")
  want = canon_raw(DISCLAIMER)
  found = 0
  for (i = 1; i <= N[k]; i++) if (T[C[k, i]] == "s" && V[C[k, i]] == want) found = 1
  if (!found) bad("manifest.json limitations does not hold the verbatim disclaimer: " DISCLAIMER)
}
function check_version(o,  i, key, k) {
  for (i = 1; i <= N[o]; i++) {
    key = K[o, i]
    if (key != "tool" && key != "version" && key != "build") bad("unexpected member \"" key "\" (allowed: tool, version, build)")
  }
  if (text(o, "tool", "the object") != canon_raw(ENVIRON["JSON_TOOL"])) bad("member \"tool\" is not \"" ENVIRON["JSON_TOOL"] "\"")
  if (text(o, "version", "the object") != canon_raw(ENVIRON["JSON_VERSION"])) bad("member \"version\" differs from the --version line (" ENVIRON["JSON_VERSION"] ")")
  k = member(o, "build")
  if (k && T[k] != "s") bad("member \"build\" must be a string")
}
function check_doctor(o,  k, i, e, id, st, prev) {
  if (text(o, "schema_version", "the report") != "plectarium.doctor.v1") bad("schema_version is not \"plectarium.doctor.v1\"")
  if (text(o, "tool", "the report") != canon_raw(ENVIRON["JSON_TOOL"])) bad("member \"tool\" is not \"" ENVIRON["JSON_TOOL"] "\"")
  if (text(o, "version", "the report") != canon_raw(ENVIRON["JSON_VERSION"])) bad("member \"version\" differs from the --version line (" ENVIRON["JSON_VERSION"] ")")
  st = text(o, "status", "the report")
  if (st != "ok" && st != "degraded" && st != "error") bad("status must be ok, degraded or error")
  if (st != "ok") bad("status is \"" st "\" although the command exited 0")
  k = member(o, "offline")
  if (!k || T[k] != "t") bad("member \"offline\" is not the JSON literal true")
  k = member(o, "checks")
  if (!k || T[k] != "a" || N[k] < 1) bad("member \"checks\" must be a non-empty array")
  if (N[o] != 6) bad("the report must hold exactly six members: schema_version, tool, version, status, offline and checks")
  prev = ""
  for (i = 1; i <= N[k]; i++) {
    e = C[k, i]
    if (T[e] != "o") bad("checks[" (i - 1) "] is not an object")
    id = text(e, "id", "checks[" (i - 1) "]")
    st = text(e, "status", "checks[" (i - 1) "]")
    text(e, "detail", "checks[" (i - 1) "]", 1)
    if (N[e] != 3) bad("checks[" (i - 1) "] must hold exactly three members: id, status and detail")
    if (i > 1 && compare(prev, id) >= 0) bad("check ids must be unique and in ascending ASCII byte order (checks[" (i - 1) "])")
    prev = id
    if (st != "ok" && st != "degraded" && st != "error") bad("checks[" (i - 1) "] status must be ok, degraded or error")
    if (st != "ok") bad("checks[" (i - 1) "] has status \"" st "\" although the report status is ok")
  }
}
function check_sbom(o) {
  text(o, "spdxVersion", "SBOM.spdx.json")
}
BEGIN {
  RS = ","
  for (i = 1; i < 32; i++) ctrl = ctrl sprintf("%c", i)
  if (length(sprintf("%c", 233)) != 1) { print "this awk does not write single bytes in the C locale"; broken = 1; exit 1 }
  FAMILY_ID = "standalone-capability-family"
  FAMILY_SCHEMA = "standalone-capability-manifest.v0"
  DISCLAIMER = "Discovery describes the release. It grants no trust, installation, adoption, compatibility, permission acceptance or execution authority."
}
{ rec[NR] = $0 }
END {
  if (broken) exit 1
  nrec = NR
  if (nrec == 0) die("empty document")
  ri = 1; cur = rec[1]; clen = length(cur); ci = 1
  settle()
  skip_ws()
  if (eof) die("empty document")
  if (c != "{") die("top-level value is not an object")
  root = parse_value()
  skip_ws()
  if (!eof) die("unexpected data after the JSON value")
  mode = ENVIRON["JSON_MODE"]
  if (mode == "manifest") check_manifest(root)
  else if (mode == "version") check_version(root)
  else if (mode == "doctor") check_doctor(root)
  else if (mode == "sbom") { check_sbom(root); exit 0 }
  emit(root)
  printf "\n"
}
'

# json_check <file> <label> <mode> <version-or-empty> [<canonical-out>]
json_check() {
  [ -f "$1" ] || fail "$2 is missing or not a regular file"
  [ -s "$1" ] || fail "$2 is empty"
  no_nul "$1" "$2"
  utf8_check "$1" "$2"
  { cat "$1" && echo; } >"$WORK/json.in" || fail "cannot read $2"
  JSON_MODE=$3 JSON_TOOL=$TOOL JSON_VERSION=$4 JSON_WRAPPER=${PRE_WRAPPER:-} awk "$JSON_AWK" "$WORK/json.in" >"$WORK/json.out" ||
    fail "$2 is not acceptable: $(sed -e '1q' "$WORK/json.out")"
  if [ $# -ge 5 ]; then
    cp "$WORK/json.out" "$5"
  fi
}

# --- archive member list: typed, canonical and checked before unpacking -------
#
# Reads the plain listing (one member name per line) and then the typed listing
# (`tar -tv`) of the same archive. Every member must be a regular file or a
# directory without a set-id bit, its typed line must end with exactly its
# name (a hard link shown as a plain file fails here), and its name must be a
# clean relative path. Prints "W<TAB>wrapper", "A<TAB>path" for every path and
# implied directory, and "P<TAB>path" for every regular file relative to the
# payload root except SHA256SUMS. Problems are printed as "!<TAB>text".

MEMBERS_AWK='
function problem(kind, detail) { printf "!\t%s: %s\n", kind, detail; bad = 1 }
FNR == NR { name[FNR] = $0; names = FNR; next }
{
  lines = FNR
  if (FNR > names) next
  raw = name[FNR]; line = $0
  kind = substr(line, 1, 1)
  if (kind != "-" && kind != "d") { problem("link or special member", line); next }
  mode = substr(line, 1, 10)
  if (mode !~ /^[-d][-r][-w][-xsS][-r][-w][-xsS][-r][-w][-xtT]$/) { problem("unreadable mode field", line); next }
  if (substr(mode, 4, 1) ~ /[sS]/ || substr(mode, 7, 1) ~ /[sS]/) { problem("set-id mode bit", line); next }
  cut = length(line) - length(raw)
  if (raw == "" || cut < 2 || substr(line, cut + 1) != raw || substr(line, cut, 1) != " ") {
    problem("typed listing does not end with the member name (a link, or a name this tar cannot print literally)", line)
    next
  }
  nf = split(substr(line, 1, cut - 1), f, " ")
  shape = 0
  if (nf == 5 && f[2] ~ /\// && f[3] ~ /^[0-9]+$/ && f[4] ~ /^[0-9]+-[0-9]+-[0-9]+$/ && f[5] ~ /^[0-9]+:[0-9]+(:[0-9]+)?$/) shape = 1
  if (nf == 8 && f[2] ~ /^[0-9]+$/ && f[5] ~ /^[0-9]+$/ && f[6] ~ /^[A-Za-z]+$/ && f[7] ~ /^[0-9]+$/ && f[8] ~ /^[0-9:]+$/) shape = 1
  if (!shape || length(f[1]) > 11) { problem("typed listing format is not understood (unpack the archive yourself and use --dir)", line); next }

  p = raw
  if (kind == "d") sub(/\/$/, "", p)
  if (p == "") { problem("empty member name", raw); next }
  if (substr(p, 1, 1) == "/") { problem("absolute member name", raw); next }
  if (index(p, "\\") > 0) { problem("backslash in member name (or a name this tar cannot print literally)", raw); next }
  if (substr(p, 1, 1) == "-") { problem("member name starts with -", raw); next }
  n = split(p, part, "/")
  clean = 1
  for (i = 1; i <= n && clean; i++) {
    if (part[i] == "") { problem("empty path component (repeated or trailing /)", raw); clean = 0 }
    else if (part[i] == "." || part[i] == "..") { problem("dot or dot-dot path component", raw); clean = 0 }
    else if (substr(part[i], 1, 1) == " " || substr(part[i], length(part[i]), 1) == " ") { problem("path component starts or ends with a space", raw); clean = 0 }
  }
  if (!clean) next
  if (p in seen) { problem("duplicate member name after normalization", raw); next }
  seen[p] = 1
  if (kind == "-") isfile[p] = 1
  else isdir[p] = 1
  prefix = ""
  for (i = 1; i < n; i++) {
    prefix = (i == 1 ? part[1] : prefix "/" part[i])
    isdir[prefix] = 1
  }
  first[part[1]] = 1
}
END {
  if (lines != names) problem("listing mismatch", "the plain and the typed listing differ in length (a member name holds a newline)")
  for (p in isfile) if (p in isdir) problem("file/directory collision", p)
  if (bad) exit 1
  wrapper = ""
  if (!("SHA256SUMS" in isfile)) {
    count = 0
    for (w in first) { count++; wrapper = w }
    if (count != 1 || !((wrapper "/SHA256SUMS") in isfile)) {
      problem("layout", "the payload must sit at the archive root or inside exactly one top-level directory, with its SHA256SUMS")
      exit 1
    }
  }
  for (p in isfile) {
    rel = (wrapper == "" ? p : substr(p, length(wrapper) + 2))
    if (substr(rel, 1, 1) == "-") problem("payload path starts with -", p)
  }
  if (bad) exit 1
  printf "W\t%s\n", wrapper
  for (p in isdir) printf "A\t%s\n", p
  for (p in isfile) {
    printf "A\t%s\n", p
    rel = (wrapper == "" ? p : substr(p, length(wrapper) + 2))
    if (rel != "SHA256SUMS") printf "P\t%s\n", rel
  }
}
'

# check_case_collisions <paths-file> <context>: ASCII case-folding always runs;
# if any non-ASCII byte appears, require Unicode case-folding + NFD/NFC checks
# via python3 so Unicode filesystem aliases cannot slip past pre-extraction.
check_case_collisions() {
  _cfile=$1
  _cctx=$2
  tr 'A-Z' 'a-z' <"$_cfile" | sort | uniq -d >"$WORK/report"
  if [ -s "$WORK/report" ]; then
    show "$WORK/report"
    fail "$_cctx collide on a case-insensitive filesystem (shown case-folded)"
  fi
  if grep -q '[^ -~]' "$_cfile"; then
    if ! command -v python3 >/dev/null 2>&1; then
      fail "$_cctx contain non-ASCII pathnames, which require python3 to check Unicode case-fold and NFD/NFC filesystem aliases"
    fi
    python3 -I -B - "$_cfile" >"$WORK/report" <<'PY' || { show "$WORK/report"; fail "$_cctx collide under Unicode case-folding or NFD/NFC normalization"; }
import sys, unicodedata
seen = {}
dups = []
with open(sys.argv[1], "rb") as fh:
    for raw in fh:
        line = raw.rstrip(b"\n")
        try:
            text = line.decode("utf-8")
        except UnicodeDecodeError:
            print("non-UTF-8 pathname: %r" % (line,))
            sys.exit(1)
        for form in ("NFD", "NFC"):
            key = (form, unicodedata.normalize(form, text).casefold())
            prev = seen.get(key)
            if prev is not None and prev != text:
                dups.append("%s <-> %s (%s casefold)" % (prev, text, form))
            else:
                seen[key] = text
if dups:
    for item in dups[:20]:
        print(item)
    sys.exit(1)
PY
  fi
}

# --- locate the payload root ---------------------------------------------------

if [ -n "$ARCHIVE" ]; then
  need tar
  case $ARCHIVE in
    *.tar.gz | *.tgz) ;;
    *) die_usage "--archive accepts .tar.gz or .tgz; unpack other formats and use --dir" ;;
  esac
  [ -f "$ARCHIVE" ] || fail "archive not found: $ARCHIVE"

  # Member names must be listed literally. GNU tar otherwise escapes bytes
  # outside ASCII, and bsdtar does so unless a UTF-8 locale is in effect. A
  # name that still arrives escaped holds a backslash and is refused below.
  TAR_FLAVOR=other
  TAR_LOCALE=C
  case $(tar --version 2>/dev/null || :) in
    *"GNU tar"*) TAR_FLAVOR=gnu ;;
    *bsdtar*)
      TAR_FLAVOR=bsd
      if command -v locale >/dev/null 2>&1; then
        locale -a >"$WORK/locales" 2>/dev/null || :
        for _locale in C.UTF-8 C.utf8 en_US.UTF-8 en_US.utf8; do
          if grep -q -x -F -e "$_locale" "$WORK/locales"; then
            TAR_LOCALE=$_locale
            break
          fi
        done
      fi
      ;;
  esac
  tar_list() {
    case $TAR_FLAVOR in
      gnu) tar --quoting-style=literal --numeric-owner "$@" ;;
      bsd) LC_ALL=$TAR_LOCALE tar --numeric-owner "$@" ;;
      *) tar "$@" ;;
    esac
  }

  # Some tar implementations rewrite unsafe member names and only warn. A
  # listing that is not silent means reader and archive disagree: refuse it.
  # The exit status and stderr of each listing are kept, never piped away.
  tar_list -tzf "$ARCHIVE" >"$WORK/members" 2>"$WORK/tar.err" || {
    show "$WORK/tar.err"
    fail "cannot list archive members (not a readable gzip tar): $ARCHIVE"
  }
  if [ -s "$WORK/tar.err" ]; then
    show "$WORK/tar.err"
    fail "tar reported a problem while listing archive members"
  fi
  [ -s "$WORK/members" ] || fail "archive has no members: $ARCHIVE"
  tar_list -tvzf "$ARCHIVE" >"$WORK/tv" 2>"$WORK/tar.err" || {
    show "$WORK/tar.err"
    fail "cannot list archive member types: $ARCHIVE"
  }
  if [ -s "$WORK/tar.err" ]; then
    show "$WORK/tar.err"
    fail "tar reported a problem while listing archive member types"
  fi

  if grep -n '[[:cntrl:]]' "$WORK/members" >"$WORK/report"; then
    show "$WORK/report"
    fail "archive member name holds a control character"
  fi
  if ! awk "$MEMBERS_AWK" "$WORK/members" "$WORK/tv" >"$WORK/classified"; then
    grep '^!' "$WORK/classified" | sed -e 's/^!.//' >"$WORK/report" || :
    show "$WORK/report"
    fail "archive member list is unsafe; nothing was unpacked ($(sed -e '1q' "$WORK/report" | sed -e 's/: .*//'))"
  fi
  # Two names that differ only by letter case or Unicode normalization alias on
  # case-insensitive / APFS/HFS+ filesystems, where a later member overwrites an earlier one.
  awk -F '\t' '$1 == "A" { print substr($0, 3) }' "$WORK/classified" >"$WORK/paths"
  check_case_collisions "$WORK/paths" "archive member names (nothing was unpacked)"
  PRE_WRAPPER=$(awk -F '\t' '$1 == "W" { print substr($0, 3) }' "$WORK/classified")
  awk -F '\t' '$1 == "P" { print substr($0, 3) }' "$WORK/classified" | sort >"$WORK/premembers"
  say "archive lists only regular files and directories with clean, unique names and no set-id bit"

  mkdir "$WORK/x"
  tar -xzf "$ARCHIVE" -C "$WORK/x" 2>"$WORK/tar.err" || {
    show "$WORK/tar.err"
    fail "cannot unpack archive: $ARCHIVE"
  }
  if [ -n "$PRE_WRAPPER" ]; then
    ROOT=$WORK/x/$PRE_WRAPPER
  else
    ROOT=$WORK/x
  fi
  if [ ! -d "$ROOT" ] || [ -L "$ROOT" ]; then
    fail "the unpacked payload root is not a directory"
  fi
  SUBJECT=$ARCHIVE
else
  while :; do
    case $DIR in
      /) break ;;
      */) DIR=${DIR%/} ;;
      *) break ;;
    esac
  done
  [ ! -L "$DIR" ] || fail "--dir is a symbolic link: $DIR (name the real directory)"
  [ -d "$DIR" ] || fail "not a directory: $DIR"
  ROOT=$DIR
  SUBJECT=$DIR
fi

ROOT=$(cd -P "$ROOT" && pwd -P) || fail "cannot enter payload root"

# --- tree hygiene: enumerate before trusting any path ---------------------------

NL='
'
_weird=$(cd "$ROOT" && find . -name "*${NL}*" -print | sed -e '1q')
[ -z "$_weird" ] || fail "a file name holds a newline"

(cd "$ROOT" && find . ! -type d ! -type f -print) >"$WORK/report" ||
  fail "cannot enumerate the payload tree"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "payload holds a symbolic link or special file (only regular files and directories are allowed)"
fi
(cd "$ROOT" && find . \( -type f -o -type d \) \( -perm -4000 -o -perm -2000 \) -print) >"$WORK/report" ||
  fail "cannot enumerate the payload tree"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "payload holds a set-user-ID or set-group-ID file or directory"
fi
# A hard link is not a regular member of its own: two names share one file, so
# a write through one name changes the other.
(cd "$ROOT" && find . -type f -links +1 -print) >"$WORK/report" ||
  fail "cannot enumerate the payload tree"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "payload holds a multiply hard-linked regular file"
fi
(cd "$ROOT" && find . -print) >"$WORK/paths" || fail "cannot enumerate the payload tree"
check_case_collisions "$WORK/paths" "payload paths"
say "tree holds only regular files and directories: none set-id, hard-linked or case-colliding"

# --- closed top-level layout ----------------------------------------------------

(cd "$ROOT" && ls -A) >"$WORK/top"
while IFS= read -r _entry; do
  case $_entry in
    bin | lib | runtime | THIRD_PARTY_NOTICES)
      [ -d "$ROOT/$_entry" ] || fail "$_entry must be a directory"
      ;;
    manifest.json | SHA256SUMS | LICENSE | SKILL.md | SBOM.spdx.json)
      [ -f "$ROOT/$_entry" ] || fail "$_entry must be a regular file"
      ;;
    *)
      fail "unexpected top-level entry: $_entry (allowed: bin/ manifest.json SHA256SUMS LICENSE SKILL.md THIRD_PARTY_NOTICES/ SBOM.spdx.json lib/ runtime/)"
      ;;
  esac
done <"$WORK/top"

[ -d "$ROOT/bin" ] || fail "missing bin/"
ENTRY=
if [ -f "$ROOT/bin/$TOOL" ]; then
  ENTRY=bin/$TOOL
elif [ -f "$ROOT/bin/$TOOL.exe" ]; then
  ENTRY=bin/$TOOL.exe
elif [ -e "$ROOT/bin/$TOOL.cmd" ] || [ -e "$ROOT/bin/$TOOL.bat" ] || [ -e "$ROOT/bin/$TOOL.ps1" ]; then
  fail "bin/ offers a script launcher (.cmd/.bat/.ps1); the contract requires bin/$TOOL or a native bin/$TOOL.exe (shell launchers re-parse arguments, which breaks direct argv)"
else
  fail "missing entry point: bin/$TOOL (or bin/$TOOL.exe)"
fi
# Judge the mode bits, not this caller's access rights (root and some shared
# mounts answer "executable" for any file).
[ -n "$(find "$ROOT/$ENTRY" -prune -type f -perm -100 -print)" ] ||
  fail "entry point is not executable (owner execute bit unset): $ENTRY"
[ -s "$ROOT/$ENTRY" ] || fail "entry point is empty: $ENTRY"
(cd "$ROOT/bin" && ls -A) >"$WORK/bin"
while IFS= read -r _entry; do
  [ "bin/$_entry" = "$ENTRY" ] ||
    fail "bin/ must hold exactly one public entry point; unexpected: bin/$_entry"
done <"$WORK/bin"
say "entry point $ENTRY is present and executable"

# The manifest is read as data only. Its identity is checked before anything
# from the payload runs, and its canonical form is kept for the discovery
# comparison of --run-cli.
json_check "$ROOT/manifest.json" manifest.json manifest "$EXPECT_VERSION" "$WORK/manifest.canon"
cp "$WORK/json.in" "$WORK/manifest.in"
if [ -n "$EXPECT_VERSION" ]; then
  say "manifest.json is one valid UTF-8 JSON object with its identity members and version $EXPECT_VERSION"
else
  say "manifest.json is one valid UTF-8 JSON object with its identity members"
fi

[ -f "$ROOT/LICENSE" ] || fail "missing LICENSE"
[ -s "$ROOT/LICENSE" ] || fail "LICENSE is empty"
[ -f "$ROOT/SHA256SUMS" ] || fail "missing SHA256SUMS"
[ -s "$ROOT/SHA256SUMS" ] || fail "SHA256SUMS is empty"

if [ -e "$ROOT/SKILL.md" ]; then
  [ -s "$ROOT/SKILL.md" ] || fail "SKILL.md is empty"
elif [ "$REQUIRE_SKILL" -eq 1 ]; then
  fail "SKILL.md is required (--require-skill) but missing"
fi

if [ "$REQUIRE_NOTICES" -eq 1 ] || [ -e "$ROOT/runtime" ] || [ -e "$ROOT/lib" ]; then
  [ -d "$ROOT/THIRD_PARTY_NOTICES" ] ||
    fail "THIRD_PARTY_NOTICES/ is required (bundled runtime/ or lib/ payload, or --require-notices) but missing"
  _notice=$(cd "$ROOT" && find THIRD_PARTY_NOTICES -type f -size +0c -print | sed -e '1q')
  [ -n "$_notice" ] ||
    fail "THIRD_PARTY_NOTICES/ holds no non-empty regular file; an empty notices directory cannot meet the requirement"
  say "THIRD_PARTY_NOTICES/ holds at least one non-empty file"
fi

if [ -e "$ROOT/SBOM.spdx.json" ]; then
  json_check "$ROOT/SBOM.spdx.json" SBOM.spdx.json sbom ""
  say "SBOM.spdx.json is an SPDX JSON object"
fi

# --- SHA256SUMS: record format --------------------------------------------------

# Every later step reads this private copy. The copy inside the payload is
# compared with it again after the CLI has run.
SUMS=$WORK/orig.SHA256SUMS
cp "$ROOT/SHA256SUMS" "$SUMS" || fail "cannot read SHA256SUMS"
no_nul "$SUMS" SHA256SUMS
if grep -q '[[:cntrl:]]' "$SUMS"; then
  fail "SHA256SUMS holds a control character (CR line endings and TAB are not allowed)"
fi
[ -z "$(tail -c 1 "$SUMS")" ] || fail "SHA256SUMS must end with LF after its last record"
utf8_check "$SUMS" SHA256SUMS

_line=0
{
  while IFS= read -r _record || [ -n "$_record" ]; do
    _line=$((_line + 1))
    _rest=${_record#????????????????????????????????????????????????????????????????}
    [ "$_rest" != "$_record" ] ||
      fail "SHA256SUMS line $_line: expected 64 hex digits, two spaces and a path"
    _digest=${_record%"$_rest"}
    case $_digest in
      *[!0-9a-f]*) fail "SHA256SUMS line $_line: digest must be 64 lowercase hexadecimal digits" ;;
    esac
    case $_rest in
      "  "?*) _path=${_rest#"  "} ;;
      *) fail "SHA256SUMS line $_line: digest must be followed by exactly two spaces and a path" ;;
    esac
    case $_path in
      /*) fail "SHA256SUMS line $_line: absolute path: $_path" ;;
      *\\*) fail "SHA256SUMS line $_line: backslash in path: $_path" ;;
      .. | ../* | */.. | */../*) fail "SHA256SUMS line $_line: '..' component: $_path" ;;
      . | ./* | */. | */./*) fail "SHA256SUMS line $_line: '.' component or leading './': $_path" ;;
      */ | *//*) fail "SHA256SUMS line $_line: empty path component: $_path" ;;
      " "* | *" " | *"/ "* | *" /"* | -*) fail "SHA256SUMS line $_line: ambiguous path (a component starts or ends with a space, or the path starts with '-'): $_path" ;;
      SHA256SUMS) fail "SHA256SUMS line $_line: SHA256SUMS must not list itself" ;;
    esac
    printf '%s\n' "$_path"
  done
} <"$SUMS" >"$WORK/listed"

[ -s "$WORK/listed" ] || fail "SHA256SUMS holds no record"
sort "$WORK/listed" >"$WORK/listed.sorted"
uniq -d "$WORK/listed.sorted" >"$WORK/report"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "SHA256SUMS lists a path more than once"
fi
cmp -s "$WORK/listed" "$WORK/listed.sorted" ||
  fail "SHA256SUMS records are not in ascending byte order of their path names"
say "SHA256SUMS records are well formed, valid UTF-8, unique, safe and ordered"

# --- SHA256SUMS: two-way inventory, then every byte -----------------------------

inventory() {
  (cd "$ROOT" && find . -type f -print) >"$WORK/inv.raw" || fail "cannot enumerate the payload tree"
  sed -e 's|^\./||' "$WORK/inv.raw" | grep -v -x -F SHA256SUMS | sort
}

if [ -n "$ARCHIVE" ]; then
  # The member list taken before unpacking must be the inventory, name for
  # name: unpacking may neither drop, merge nor add a regular file.
  if ! cmp -s "$WORK/premembers" "$WORK/listed.sorted"; then
    comm -3 "$WORK/premembers" "$WORK/listed.sorted" >"$WORK/report"
    show "$WORK/report"
    fail "the archive's regular-file members differ from SHA256SUMS (left: member not listed; right: record without a member)"
  fi
fi
inventory >"$WORK/actual"
comm -23 "$WORK/actual" "$WORK/listed.sorted" >"$WORK/report"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "$(($(wc -l <"$WORK/report"))) shipped file(s) are not listed in SHA256SUMS"
fi
comm -13 "$WORK/actual" "$WORK/listed.sorted" >"$WORK/report"
if [ -s "$WORK/report" ]; then
  show "$WORK/report"
  fail "$(($(wc -l <"$WORK/report"))) SHA256SUMS record(s) name no shipped regular file"
fi
FILES=$(($(wc -l <"$WORK/actual")))
if [ -n "$ARCHIVE" ]; then
  say "inventory is complete in both directions and equals the archive member list ($FILES files besides SHA256SUMS)"
else
  say "inventory is complete in both directions ($FILES files besides SHA256SUMS)"
fi

if [ -e "$ROOT/SKILL.md" ]; then
  grep -q -x -F SKILL.md "$WORK/listed" || fail "SKILL.md is not covered by SHA256SUMS"
  say "SKILL.md is non-empty and covered by SHA256SUMS"
fi

# verify_digests <failure-message>: hash every file against the private copy.
verify_digests() {
  if ! (cd "$ROOT" && sha256_check "$SUMS") >"$WORK/hashes" 2>&1; then
    grep -v ': OK$' "$WORK/hashes" >"$WORK/report" || :
    show "$WORK/report"
    fail "$1"
  fi
  [ "$(grep -c ': OK$' "$WORK/hashes")" -eq "$FILES" ] ||
    fail "checksum tool verified a different number of files than the inventory holds"
}
verify_digests "SHA-256 mismatch: file bytes differ from SHA256SUMS"
say "all $FILES files match their SHA-256 digests"

# --- baseline CLI in a stripped environment --------------------------------------

# tree_snapshot <out>: type, permission bits and path of every entry.
tree_snapshot() {
  (cd "$ROOT" && find . -exec ls -ldn {} +) >"$WORK/ls.out" 2>"$WORK/ls.err" ||
    fail "cannot record the payload tree"
  awk '{
    at = index($0, " ./")
    print substr($1, 1, 10) " " (at > 0 ? substr($0, at + 1) : ".")
  }' "$WORK/ls.out" | sort >"$1"
}

if [ "$RUN_CLI" -eq 1 ]; then
  need env
  CLI_HOME=$WORK/home
  CLI_CWD=$WORK/cwd
  mkdir -p "$CLI_HOME/tmp" "$CLI_CWD"
  CLEAN_PATH=/usr/bin:/bin
  WINDOWS=0
  case $(uname -s 2>/dev/null || echo unknown) in
    MINGW* | MSYS* | CYGWIN*)
      # Win32 processes need these variables to start; the temp profile keeps
      # every per-user location inside the directory removed on exit.
      WINDOWS=1
      WIN_HOME=$CLI_HOME
      if command -v cygpath >/dev/null 2>&1; then
        WIN_HOME=$(cygpath -w "$CLI_HOME")
        CLEAN_PATH=$CLEAN_PATH:$(cygpath -S)
      fi
      ;;
  esac

  clean_exec() {
    if [ "$WINDOWS" -eq 1 ]; then
      exec env -i PATH="$CLEAN_PATH" HOME="$CLI_HOME" TMPDIR="$CLI_HOME/tmp" LC_ALL=C \
        SYSTEMROOT="${SYSTEMROOT:-}" WINDIR="${WINDIR:-}" COMSPEC="${COMSPEC:-}" \
        PATHEXT="${PATHEXT:-}" SYSTEMDRIVE="${SYSTEMDRIVE:-}" \
        USERPROFILE="$WIN_HOME" APPDATA="$WIN_HOME" LOCALAPPDATA="$WIN_HOME" \
        TEMP="$WIN_HOME\\tmp" TMP="$WIN_HOME\\tmp" "$@"
    else
      exec env -i PATH="$CLEAN_PATH" HOME="$CLI_HOME" TMPDIR="$CLI_HOME/tmp" LC_ALL=C "$@"
    fi
  }

  # run_cli <expected-status> <label> <argument>...
  # stdout goes to $WORK/cli.out and stderr to $WORK/cli.err.
  run_cli() {
    _want=$1
    _label=$2
    shift 2
    _status=0
    (cd "$CLI_CWD" && clean_exec "$ROOT/$ENTRY" "$@") >"$WORK/cli.out" 2>"$WORK/cli.err" </dev/null ||
      _status=$?
    if [ "$_status" -ne "$_want" ]; then
      show "$WORK/cli.err"
      if [ "$_status" -eq 1 ] && [ "$_label" = "doctor --json" ]; then
        show "$WORK/cli.out"
        fail "'$TOOL doctor --json' exited 1: the report is degraded or error on this clean host (expected ok, exit 0)"
      fi
      fail "'$TOOL $_label' exited with status $_status (expected $_want)"
    fi
  }
  # one_value <label>: stdout holds something and ends with LF.
  one_value() {
    [ -s "$WORK/cli.out" ] || fail "'$TOOL $1' wrote nothing to stdout"
    [ -z "$(tail -c 1 "$WORK/cli.out")" ] || fail "'$TOOL $1' stdout does not end with LF"
  }

  # The install tree must survive the run unchanged. An archive unpacked here
  # is made read-only first, as a release must run from a read-only location.
  # A --dir tree keeps the permissions its owner gave it.
  if [ -n "$ARCHIVE" ]; then
    chmod -R a-w "$WORK/x" || fail "cannot make the unpacked tree read-only"
  elif [ -w "$ROOT" ]; then
    note "--dir tree is writable by this user and is checked as it stands; mount it read-only for the strictest run"
  fi
  tree_snapshot "$WORK/tree.before"

  run_cli 0 --version --version
  one_value --version
  [ "$(($(wc -l <"$WORK/cli.out")))" -eq 1 ] || fail "'$TOOL --version' must print exactly one line"
  _version_line=$(cat "$WORK/cli.out")
  case $_version_line in
    "$TOOL "?*) REPORTED_VERSION=${_version_line#"$TOOL "} ;;
    *) fail "'$TOOL --version' must print '$TOOL <version>'; got: $_version_line" ;;
  esac
  case $REPORTED_VERSION in
    *[!!-~]*) fail "'$TOOL --version' must print '$TOOL <version>' with a version of printable ASCII and no space; got: $_version_line" ;;
  esac
  if [ -n "$EXPECT_VERSION" ] && [ "$REPORTED_VERSION" != "$EXPECT_VERSION" ]; then
    fail "'$TOOL --version' reports $REPORTED_VERSION; expected $EXPECT_VERSION"
  fi
  JSON_MODE=manifest JSON_TOOL=$TOOL JSON_VERSION=$REPORTED_VERSION JSON_WRAPPER=${PRE_WRAPPER:-} awk "$JSON_AWK" "$WORK/manifest.in" >"$WORK/json.out" ||
    fail "'$TOOL --version' reports $REPORTED_VERSION, but $(sed -e '1q' "$WORK/json.out")"
  say "--version exits 0 and prints '$_version_line', the version of manifest.json"

  run_cli 0 "--version --json" --version --json
  one_value "--version --json"
  json_check "$WORK/cli.out" "'$TOOL --version --json' stdout" version "$REPORTED_VERSION"
  say "--version --json exits 0 with exactly tool and version (and an optional build string)"

  run_cli 0 "doctor --json" doctor --json
  one_value "doctor --json"
  json_check "$WORK/cli.out" "'$TOOL doctor --json' stdout" doctor "$REPORTED_VERSION"
  say "doctor --json exits 0 with a complete plectarium.doctor.v1 report: status ok, offline true, ordered checks all ok"

  # One invocation only: the captured output is the output that is compared.
  run_cli 0 "discover --json" discover --json
  one_value "discover --json"
  json_check "$WORK/cli.out" "'$TOOL discover --json' stdout" object "" "$WORK/discover.canon"
  cmp -s "$WORK/manifest.canon" "$WORK/discover.canon" ||
    fail "'$TOOL discover --json' does not emit the same JSON object as the shipped manifest.json"
  say "discover --json exits 0 and emits the same JSON object as manifest.json"

  run_cli 2 "--plectarium-invalid-option-probe" --plectarium-invalid-option-probe
  [ ! -s "$WORK/cli.out" ] ||
    fail "'$TOOL --plectarium-invalid-option-probe' wrote to stdout; invalid argv must exit 2 and leave stdout empty"
  [ -s "$WORK/cli.err" ] ||
    fail "'$TOOL --plectarium-invalid-option-probe' wrote no usage diagnostic to stderr"
  say "invalid argv exits 2, leaves stdout empty and explains usage on stderr"

  # Nothing may appear, vanish or change inside the payload: no new file or
  # empty directory (for example __pycache__), no changed mode, no hard link, no
  # special file and no changed byte. The inventory is judged against the copy
  # taken before the run, never against a SHA256SUMS the CLI could have rewritten.
  if [ ! -f "$ROOT/SHA256SUMS" ] || ! cmp -s "$ROOT/SHA256SUMS" "$SUMS"; then
    fail "the CLI changed SHA256SUMS inside its own install tree"
  fi
  (cd "$ROOT" && find . ! -type d ! -type f -print) >"$WORK/report" || fail "cannot re-enumerate the payload tree"
  if [ -s "$WORK/report" ]; then
    show "$WORK/report"
    fail "the CLI created a symbolic link or special file inside its own install tree"
  fi
  (cd "$ROOT" && find . \( -type f -o -type d \) \( -perm -4000 -o -perm -2000 \) -print) >"$WORK/report" ||
    fail "cannot re-enumerate the payload tree"
  if [ -s "$WORK/report" ]; then
    show "$WORK/report"
    fail "the CLI created or enabled a set-user-ID or set-group-ID file or directory inside its own install tree"
  fi
  (cd "$ROOT" && find . -type f -links +1 -print) >"$WORK/report" || fail "cannot re-enumerate the payload tree"
  if [ -s "$WORK/report" ]; then
    show "$WORK/report"
    fail "the CLI created a hard-linked file inside its own install tree"
  fi
  tree_snapshot "$WORK/tree.after"
  if ! cmp -s "$WORK/tree.before" "$WORK/tree.after"; then
    comm -3 "$WORK/tree.before" "$WORK/tree.after" >"$WORK/report"
    show "$WORK/report"
    fail "the CLI changed its own install tree (an entry appeared, vanished or changed its type or mode)"
  fi
  verify_digests "the CLI modified files inside its own install tree"
  say "the CLI left its install tree unchanged: same entries, types, modes, link counts, SHA256SUMS and file bytes"
fi

if [ "$RUN_CLI" -eq 1 ]; then
  printf 'PASS: %s (%s): layout, manifest identity, complete SHA256SUMS inventory of %s files and baseline CLI verified in a stripped environment (network access is not denied by this script)\n' \
    "$TOOL" "$SUBJECT" "$FILES"
else
  printf 'PASS: %s (%s): layout, manifest identity and complete SHA256SUMS inventory of %s files verified (CLI not run)\n' \
    "$TOOL" "$SUBJECT" "$FILES"
fi
