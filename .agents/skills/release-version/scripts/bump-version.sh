#!/usr/bin/env bash
# Bump common version sources under a repository root.
# usage: bump-version.sh X.Y.Z [repo-root]
set -euo pipefail

if [[ $# -lt 1 || $# -gt 2 ]]; then
    echo "usage: $0 X.Y.Z [repo-root]" >&2
    exit 2
fi

version="$1"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+([.-][0-9A-Za-z.-]+)?$ ]]; then
    echo "error: version must look like X.Y.Z (got: ${version})" >&2
    exit 2
fi

if [[ $# -eq 2 ]]; then
    root="$(cd "$2" && pwd)"
else
    root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
fi

updated=0

bump_plist() {
    local plist="$1"
    if [[ -f "$plist" ]] && command -v /usr/libexec/PlistBuddy >/dev/null 2>&1; then
        if /usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$plist" >/dev/null 2>&1; then
            /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString ${version}" "$plist"
            echo "updated ${plist}: CFBundleShortVersionString = ${version}"
            updated=1
        fi
    fi
}

bump_package_json() {
    local file="$1"
    if [[ -f "$file" ]] && command -v node >/dev/null 2>&1; then
        node -e "
const fs = require('fs');
const p = process.argv[1];
const v = process.argv[2];
const j = JSON.parse(fs.readFileSync(p, 'utf8'));
if (j.version === undefined) process.exit(3);
j.version = v;
fs.writeFileSync(p, JSON.stringify(j, null, 2) + '\n');
" "$file" "$version" && {
            echo "updated ${file}: version = ${version}"
            updated=1
        } || true
    fi
}

bump_cargo_toml() {
    local file="$1"
    if [[ -f "$file" ]]; then
        if grep -qE '^\[package\]' "$file" && grep -qE '^version\s*=' "$file"; then
            # Only the [package] version key (first version= after [package]).
            awk -v ver="$version" '
                BEGIN { in_pkg=0; done=0 }
                /^\[package\]/ { in_pkg=1; print; next }
                /^\[/ { in_pkg=0 }
                in_pkg && !done && /^version[[:space:]]*=/ {
                    print "version = \"" ver "\""
                    done=1
                    next
                }
                { print }
            ' "$file" >"${file}.tmp"
            mv "${file}.tmp" "$file"
            echo "updated ${file}: version = ${version}"
            updated=1
        fi
    fi
}

bump_pyproject() {
    local file="$1"
    if [[ -f "$file" ]]; then
        python3 - "$file" "$version" <<'PY' && {
import re, sys
path, ver = sys.argv[1], sys.argv[2]
text = open(path, encoding="utf-8").read()
patterns = [
    (r'(?m)^(version\s*=\s*")[^"]*(")', rf'\g<1>{ver}\2'),
    (r"(?m)^(version\s*=\s*')[^']*(')", rf"\g<1>{ver}\2"),
]
new, n = text, 0
for pat, repl in patterns:
    new, c = re.subn(pat, repl, new, count=1)
    n += c
    if c:
        break
if n == 0:
    sys.exit(3)
open(path, "w", encoding="utf-8").write(new)
PY
            echo "updated ${file}: version = ${version}"
            updated=1
        } || true
    fi
}

bump_version_file() {
    local file="$1"
    if [[ -f "$file" ]]; then
        printf '%s\n' "$version" >"$file"
        echo "updated ${file}: ${version}"
        updated=1
    fi
}

# Prefer well-known paths; do not recurse the whole tree.
bump_plist "${root}/App/Info.plist"
bump_plist "${root}/Info.plist"
bump_package_json "${root}/package.json"
bump_cargo_toml "${root}/Cargo.toml"
bump_pyproject "${root}/pyproject.toml"
bump_version_file "${root}/VERSION"
bump_version_file "${root}/version.txt"

if [[ "$updated" -eq 0 ]]; then
    echo "error: no known version source under ${root}" >&2
    echo "looked for: App/Info.plist, Info.plist, package.json, Cargo.toml, pyproject.toml, VERSION, version.txt" >&2
    exit 1
fi
