#!/bin/bash
#
# Lints the tap. `lint.sh check` reports, `lint.sh fix` rewrites what the
# tools can fix themselves.
#   Ruby (formulae, casks, lib/)  brew style (RuboCop with Homebrew's rules)
#   Shell                         shellcheck, shfmt
#   GitHub workflows              actionlint
set -euo pipefail

readonly SHELL_FILES=(.resources/scripts/*.sh .github/hooks/pre-commit)
readonly SHFMT_ARGS=(-i 2 -ci -bn)

main() {
  local mode="${1:-check}"
  local fail=0
  local ruby=()
  local path

  for path in Formula/*.rb Casks/*.rb lib/*.rb; do
    [[ -e "${path}" ]] && ruby+=("${path}")
  done

  case "${mode}" in
    check)
      echo "== brew style"
      brew style "${ruby[@]}" || fail=1
      echo "== shfmt"
      shfmt -d "${SHFMT_ARGS[@]}" "${SHELL_FILES[@]}" || fail=1
      ;;
    fix)
      echo "== brew style --fix"
      brew style --fix "${ruby[@]}" || fail=1
      echo "== shfmt"
      shfmt -w "${SHFMT_ARGS[@]}" "${SHELL_FILES[@]}" || fail=1
      ;;
    *)
      echo "usage: lint.sh check|fix" >&2
      exit 2
      ;;
  esac

  echo "== shellcheck"
  shellcheck "${SHELL_FILES[@]}" || fail=1
  echo "== actionlint"
  actionlint || fail=1

  if ((fail != 0)); then
    echo "lint: problems found" >&2
    exit 1
  fi
  echo "lint: all clean"
}

main "$@"
