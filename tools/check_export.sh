#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
# SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
# The committed site data must equal what `lake exe export` makes now.
set -u
tmp=$(mktemp -d)
lake exe export > "$tmp/cases.json" && lake exe export topics > "$tmp/topics.json" || exit 1
bad=0
for f in cases.json topics.json; do
  if cmp -s "$tmp/$f" "docs/$f"; then echo "✅ docs/$f matches lake exe export"
  else echo "❌ docs/$f is out of date: run bash tools/export_site.sh"; bad=1; fi
done
exit $bad
