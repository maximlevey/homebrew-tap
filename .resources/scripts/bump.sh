#!/bin/bash
#
# Points a formula at a new release: rewrites its url and sha256 lines.
# Homebrew reads the version from the url, so nothing else changes.
#
# Usage: bump.sh <formula> <version> <url> <sha256>
# The url must be a GitHub release asset whose tag contains the version.
set -euo pipefail

readonly URL_RE='^https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+/releases/download/[^/]+/[^/]+$'

die() {
  echo "bump: $*" >&2
  exit 1
}

#######################################
# Checks the arguments before anything is written.
# Arguments:
#   Formula name, version, url, sha256.
#######################################
validate() {
  local name="$1" version="$2" url="$3" sha="$4"
  [[ "${name}" =~ ^[a-z0-9][a-z0-9+_.-]*$ ]] || die "bad formula name: ${name}"
  [[ "${version}" =~ ^[0-9][0-9A-Za-z.+-]*$ ]] || die "bad version: ${version}"
  [[ "${url}" =~ ${URL_RE} ]] || die "not a GitHub release asset url: ${url}"
  [[ "${url}" == *"/${version}/"* || "${url}" == *"/v${version}/"* ]] \
    || die "the url's tag is not ${version} or v${version}: ${url}"
  [[ "${sha}" =~ ^[0-9a-f]{64}$ ]] || die "bad sha256: ${sha}"
  [[ -f "Formula/${name}.rb" ]] || die "no Formula/${name}.rb; add it with just new ${name}"
}

main() {
  (($# == 4)) || die "usage: bump.sh <formula> <version> <url> <sha256>"
  local name="$1" version="$2" url="$3" sha="$4"
  local file="Formula/${name}.rb"
  local tmp
  validate "$@"

  # Only the first url and sha256 lines: the formula's stable download.
  tmp="$(mktemp)"
  awk -v url="${url}" -v sha="${sha}" '
    !u && /^  url "/ { sub(/"[^"]*"/, "\"" url "\""); u = 1 }
    !s && /^  sha256 "/ { sub(/"[^"]*"/, "\"" sha "\""); s = 1 }
    { print }
    END { if (!u || !s) exit 1 }
  ' "${file}" >"${tmp}" || {
    rm -f "${tmp}"
    die "${file} has no top-level url or sha256 line"
  }
  mv "${tmp}" "${file}"
  echo "${name} ${version}"
}

main "$@"
