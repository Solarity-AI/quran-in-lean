<!-- SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com> -->
<!-- SPDX-License-Identifier: LicenseRef-Solarity-AI-Use -->
# Design: quran-in-lean.solarityai.com

The site is 1 deep navy color world with gold highlights.

| Token | Value |
| --- | --- |
| Canvas | Navy gradient `#0a1a3a` → `#0c2450` → `#0b3a4a` (never white) |
| Highlight | Gold `#FFD166` (numbers, active filters, headings of verse groups) |
| Classical Sunni | Gold chip and left border |
| Shia | Teal `#3fd1b0` chip and left border |
| Modern | Sky `#7cc4ff` chip and left border |
| Readings in dispute | Amber `#ffb35c` "⚠ readings disagree" chip |
| Headings | Newsreader 600 |
| Body | Manrope 400–800, 17 px (19 px at 2000 px and wider) |
| Secondary text | 14 px on phones, 15 px on laptops, 17 px at 2000 px and wider |
| Radius | 22 px panels, 16 px cards, pill chips |

Rules:

- No pink or magenta anywhere.

- Every topic and reading is a collapsible card: closed shows the title and 2–4 key numbers, open shows the detail.

- Compare readings of 1 verse in rows, taking 1 scholar from each available tradition in source order. A lone reading spans the row. On phones, stack the same readings in order. Give no verdict.

- Every number and reading on the page comes from `docs/topics.json`, made by `lake exe export topics`.

- The hub (`docs/index.html`) has search, topic, tradition and check filters, a count ("42 of 226 readings"), and keeps its filters in the address.

- Data pages: a page whose list or table can grow past about 20 items ships with every data operation that fits its data: search, filters, sorting, grouping, paging or "show more", a count ("12 of 340"), bulk actions and filter state kept in the address; check this whenever such a page is built or changed.

- Check every change at 360, 1536 and 2560 px.
