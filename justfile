# homebrew-tap: Max's public Homebrew tap. Run `just` to list the recipes.

set shell := ["bash", "-euo", "pipefail", "-c"]
set positional-arguments

scripts := ".resources/scripts"
tap := "maximlevey/tap"

[private]
default:
    @just --justfile '{{ justfile() }}' --list

# Install the repo's tools and its git hooks
setup:
    brew bundle --file .resources/Brewfile
    just --justfile '{{ justfile() }}' hooks

# Point git at the repo's hooks (secret scan before every commit)
hooks:
    git config core.hooksPath .github/hooks

# Report lint problems: brew style, shfmt, shellcheck, actionlint
lint:
    {{ scripts }}/lint.sh check

# Fix what the linters can fix, then report the rest
fix:
    {{ scripts }}/lint.sh fix

# Start a formula from the template: just new <name>
new name:
    #!/bin/bash
    set -euo pipefail
    name="$1"
    [[ "${name}" =~ ^[a-z0-9][a-z0-9-]*$ ]] || { echo "new: lowercase name, e.g. setapp-cli" >&2; exit 1; }
    file="Formula/${name}.rb"
    [[ ! -e "${file}" ]] || { echo "new: ${file} already exists" >&2; exit 1; }
    class="$(printf '%s' "${name}" | awk -F- '{ for (i = 1; i <= NF; i++) printf "%s", toupper(substr($i, 1, 1)) substr($i, 2) }')"
    sed -e "s/NAME/${name}/g" -e "s/^class Name /class ${class} /" .resources/templates/formula.rb >"${file}"
    echo "${file}: fill in desc, url, sha256 and the install and test blocks"

# Audit a formula strictly, as CI does: just audit <name>
audit name:
    brew audit --strict --formula '{{ tap }}/{{ name }}'

# Install a formula from this checkout and run its test: just test <name>
test name:
    brew reinstall --formula '{{ tap }}/{{ name }}'
    brew test '{{ tap }}/{{ name }}'

# Point a formula at a new release: just bump <name> <version> <url> <sha256>
bump name version url sha256:
    {{ scripts }}/bump.sh "$@"
