#!/usr/bin/env bash
# Ensure a complete Tiki format-version-9 NNUE network exists in models/.
# Prefer a network shipped with the checked-out source. If absent, use the
# official v0.0.9 release package and verify its published SHA-256 checksum.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODELS="$ROOT/models"
mkdir -p "$MODELS"

# Exact version-9 Tiki network layout from engine/core/src/nnue/nnue.h.
EXPECTED_SIZE=35141268

is_valid_network() {
    python3 - "$1" "$EXPECTED_SIZE" <<'PY'
import pathlib
import struct
import sys

path = pathlib.Path(sys.argv[1])
expected_size = int(sys.argv[2])
try:
    size = path.stat().st_size
    with path.open("rb") as f:
        header = f.read(20)
except OSError:
    raise SystemExit(1)
if size != expected_size or len(header) != 20:
    raise SystemExit(1)
magic, version, inputs, hidden = struct.unpack("<8sIII", header)
if magic != b"TIKINNUE" or version != 9 or inputs != 22528 or hidden != 768:
    raise SystemExit(1)
PY
}

# Keep the newest compatible network by filename, matching CMake's natural sort.
mapfile -t candidates < <(find "$MODELS" -maxdepth 1 -type f -name '*.nnue' -printf '%p\n' | sort -Vr)
for candidate in "${candidates[@]}"; do
    if is_valid_network "$candidate"; then
        name="$(basename "$candidate")"
        echo "Using compatible Tiki v9 network already in source: $name"
        if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
            printf 'network_file=%s\n' "$name" >> "$GITHUB_OUTPUT"
        fi
        exit 0
    fi
done

archive="$ROOT/tiki-v0.0.9-linux-x86-64-avx2.tar.gz"
url="https://github.com/lewismj/tiki/releases/download/v0.0.9/tiki-v0.0.9-linux-x86-64-avx2.tar.gz"
expected_sha256="c83933fa3ccffa7fae83954c58840efaa910314e81a93411474f3029f51f5243"

echo "No complete Tiki v9 network was found in models/. Fetching official v0.0.9 release network."
curl --fail --location --retry 3 --retry-delay 2 "$url" --output "$archive"
printf '%s  %s\n' "$expected_sha256" "$archive" | sha256sum --check --status

mapfile -t members < <(tar -tzf "$archive" | grep -E '(^|/)models/[^/]+\.nnue$' || true)
if [[ "${#members[@]}" -ne 1 ]]; then
    echo "Expected exactly one NNUE network in the verified release package; found ${#members[@]}." >&2
    printf '%s\n' "${members[@]}" >&2
    exit 1
fi

network_name="$(basename "${members[0]}")"
tar -xOzf "$archive" "${members[0]}" > "$MODELS/$network_name"
if ! is_valid_network "$MODELS/$network_name"; then
    echo "Extracted release network failed Tiki v9 header/size validation." >&2
    exit 1
fi

echo "Installed verified Tiki v0.0.9 network: $network_name"
if [[ -n "${GITHUB_OUTPUT:-}" ]]; then
    printf 'network_file=%s\n' "$network_name" >> "$GITHUB_OUTPUT"
fi
