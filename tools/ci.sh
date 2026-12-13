#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# Every check CI runs after `lake build`. Run it locally the same way: bash tools/ci.sh
set -u
fail=0
run() { echo "▶ $*" >&2; "$@" || { echo "❌ failed: $*"; fail=1; }; }
tmp=$(mktemp -d)
run python3 tools/fetch_text.py --check
run python3 tools/gen_text.py --check
run bash tools/audit.sh
run lake exe textdump ar > "$tmp/ar.txt"
run lake exe textdump en > "$tmp/en.txt"
run python3 tools/check_text.py "$tmp/ar.txt" "$tmp/en.txt"
for extra in tools/ci.d/*.sh; do [ -e "$extra" ] && run bash "$extra"; done
if [ "$fail" = 0 ]; then echo "✅ all checks passed"; else echo "❌ some checks failed"; fi
exit $fail
