<!--
  SPDX-FileCopyrightText: 2026 Solarity AI LLC <https://solarityai.com>
  SPDX-License-Identifier: LicenseRef-Solarity-AI-Use
-->
# Sources

Every text this project uses, with its edition, license, link and SHA-256.

`python3 tools/fetch_text.py --check` checks the hashes; CI runs it on every pull request.

## Arabic text: Tanzil Uthmani

| Field | Value |
| --- | --- |
| File | `data/tanzil/quran-uthmani.txt`, byte-identical to the download |
| Download | https://tanzil.net/pub/download/index.php?quranType=uthmani&outType=txt-2&agree=true |
| Downloaded | 2026-12-12 |
| SHA-256 | `bf4f57b968d03f4131c070b1e285da9be0e0a108a21c910e872801ca273312c8` |
| License | Creative Commons Attribution 3.0; verbatim copies only, "changing it is not allowed" |
| Notice | Tanzil Quran Text (Uthmani), Copyright (C) 2007-2021 Tanzil Project, License: Creative Commons Attribution 3.0. Source: https://tanzil.net |

Every generated file with verse text (`QuranLean/Text/*.lean`) starts with that notice.

The Lean values are checked against this file byte for byte: `lake exe textdump ar` and `tools/check_text.py`.

## Surah metadata and order of revelation: Tanzil

| Field | Value |
| --- | --- |
| File | `data/tanzil/quran-data.xml`, byte-identical to the download |
| Download | https://tanzil.net/res/text/metadata/quran-data.xml |
| SHA-256 | `8867c1d88191472adec9db694b3cd9f135b1a2ef580574d32cf888dcb22c5c7a` |
| License | Creative Commons Attribution (the file's own `license="cc-by"`) |
| Used for | Verses per surah, surah names, Meccan or Medinan, order of revelation per surah |

## English text: Pickthall, 1930

| Field | Value |
| --- | --- |
| Work | Marmaduke Pickthall, *The Meaning of the Glorious Koran: An Explanatory Translation*, first published 1930 (New York: Alfred A. Knopf; London: George Allen & Unwin) |
| Source file | Project Gutenberg ebook 16955, *Three translations of the Koran (Al-Qur'an) side by side*: https://www.gutenberg.org/ebooks/16955 |
| Source SHA-256 | `3b96fa3ad318ab9d91db53b25100d5169fafe3a1ecb993e7c36ffff55bf9d8bc` (pg16955.txt, fetched 2026-12-12) |
| Extract | `data/pickthall/pickthall-1930.tsv`, the `P:` lines only |
| Extract SHA-256 | `1bc69a865d08cb8fb74b96abd57a4dfdc553488beeaefb527d34912d35a43394` |
| Verses | 6,228 of 6,236 have English; 8 are shown as a link to `https://quran.com/<surah>/<verse>` |

### Public-domain check (verified 2026-12-12)

| Check | Result |
| --- | --- |
| US status | Works published in 1930 entered the US public domain on 2026-01-01 (95 years after publication, 17 U.S.C. § 304) |
| Project Gutenberg | Lists ebook 16955 as "Public domain in the USA" |
| Elsewhere | Pickthall died in 1936, so the text is public domain in life + 70 countries since 2007 |
| Not used | Tanzil's own `en.pickthall` file: Tanzil's translation terms allow non-commercial use only |

The Yusuf Ali (`Y:`) and Shakir (`S:`) lines of the same Gutenberg file are not used.

The 8 verses with only a link: 17:32, 17:33, 39:45, 39:46, 45:31, 45:32, 56:25 and 56:26.

In the Gutenberg file the second verse of each pair is missing, and the first carries the text of the second, so both are left out rather than guessed.

## Tafsir and fiqh works

No tafsir or fiqh text is copied. A reading paraphrases a position in 1–3 sentences and cites the work and the verse, with a public link.

| Work | Tradition | Public link used |
| --- | --- | --- |
| al-Tabari, *Jami' al-Bayan* | classical Sunni | https://quran.com/<surah>:<verse>/tafsirs/ar-tafsir-al-tabari |
| Ibn Kathir, *Tafsir al-Qur'an al-'Azim* | classical Sunni | https://quran.com/<surah>:<verse>/tafsirs/en-tafisr-ibn-kathir |
| al-Qurtubi, *al-Jami' li-Ahkam al-Qur'an* | classical Sunni | https://quran.com/<surah>:<verse>/tafsirs/ar-tafseer-al-qurtubi |
| Tabatabai, *al-Mizan* | Shia | English volumes on al-islam.org, or the Arabic text |
| Muhammad Asad, *The Message of the Qur'an* (1980) | modern | Asad's note on the verse |

Copyright status of these works does not matter here, because only the citation and a short paraphrase are used.
