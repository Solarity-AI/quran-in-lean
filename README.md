<p align="center"><a href="https://solarityai.com"><img src="docs/assets/solarity-ai-logo.png" alt="Solarity AI" height="44"></a></p>

# Quran in Lean

**Live demo:** https://quran-in-lean.solarityai.com

<!-- solarity-loc:start -->
![~2,600 lines of code](.github/badges/lines-of-code.svg)
<!-- solarity-loc:end -->

The inheritance shares of Surah an-Nisa (4:11, 4:12, 4:176), written in Lean 4.

Lean proves that in every one of 1,944 family cases the estate is divided exactly: nothing is lost and nothing is given twice.

It is written as the majority Sunni reading, with Hanafi wording where the schools differ. No scholar has reviewed it yet; see [what is proven](docs/what-is-proven.md#not-proven-yet).

## Start with 1 command

```
lake build
```

On a fresh clone it checks every proof and ends with "Build completed successfully". It needs [elan](https://lean-lang.org/install/), which fetches the right Lean version. The 1st build takes a few minutes.

[What is proven, and what is not](docs/what-is-proven.md): each claim with its theorem or check.

## What Lean checks, and what it does not

| Lean checks | Lean does not check |
| --- | --- |
| That this written-down reading always works | The Quran itself |
| That every share adds up to the whole | Which school's reading is right |
| That classical textbook cases come out as taught | Heirs outside the 8 classes covered |

A difference between 2 readings is an apparent tension, shown with how scholars resolve it.

It is never called an error in the Quran.

## What is proved

| Result | Where |
| --- | --- |
| Hanafi: shares always sum to exactly 1, for all 1,944 cases | `distribute_sound` in `QuranLean/Faraid/Theorems.lean` |
| Hanafi: 'awl happens only when the fixed shares exceed the estate | `awl_only_when_over` |
| Hanafi: 12 textbook cases (Minbariyya, Umariyya, Musharraka, Umm al-Furukh, radd, 'awl) | `examples` in the same file |
| Maliki: shares sum to 1 in all cases; full siblings share in the Musharraka; no radd | `distribute_sound`, `awl_only_when_over`, `no_radd` in `QuranLean/Faraid/Maliki.lean` |
| Shafi'i: the same rules, proved again; 10 textbook cases | `distribute_sound`, `awl_only_when_over`, `no_radd` in `QuranLean/Faraid/Shafii.lean` |
| Hanbali: shares sum to 1 in all cases; 10 textbook cases | `distribute_sound`, `awl_only_when_over` in `QuranLean/Faraid/Hanbali.lean` |
| Ja'fari: shares sum to 1 in all cases; 'awl never happens; a child or parent excludes every sibling | `distribute_sound`, `no_awl`, `first_class_excludes_siblings` in `QuranLean/Faraid/Jafari.lean` |
| Every case where 2 schools differ, side by side | `results/differences.csv`, made by `lake exe export differences` |
| 114 surahs and 6,236 verses, each surah's count matching the text | `surah_count`, `verse_counts`, `verse_total` in `QuranLean/Text/Counts.lean` |
| Every verse has Pickthall's English or a quran.com link | `english_aligned` in the same file |
| The order of revelation uses every place 1–114 | `revelationOrder_perm` in `QuranLean/Text/Order.lean` |
| Every verse a reading cites exists | `r_<id>_cites` and `topic_ok` in `QuranLean/Topics/*Readings.lean` |
| No reading's rules demand opposite things in the same case | `r_<id>_followable` in the same files |
| Abrogation lists (al-Suyuti 21 pairs, Shah Wali Allah 5, no abrogation 0): every verse exists, no cycle | `suyuti_cites`, `suyuti_acyclic`, `shahWaliAllah_cites`, `shahWaliAllah_acyclic`, `noNaskh_*` in `QuranLean/Topics/Naskh.lean` |
| Abrogating surahs come no earlier in the order of revelation (per surah), except exactly 4 named al-Suyuti pairs | `suyuti_forward`, `suyuti_out_of_order_exact`, `shahWaliAllah_forward` in the same file |
| In the classical staged account, wine stages 16:67, 2:219, 4:43, 5:90–91 follow the order of revelation; the last forbids wine in every case | `wine_in_order`, `wine_final_forbids`, `wine_followable` in the same file |

Readings, tensions and their resolutions are typed in `QuranLean/Kernel/` (`Reading`, `Tension`, `Resolution`); the data format is in [data/readings/README.md](data/readings/README.md).

The Arabic text is Tanzil Uthmani, byte-identical and SHA-256 pinned; `tools/check_text.py` compares the Lean values with the pinned file. Sources and licenses: [data/SOURCES.md](data/SOURCES.md).

No `sorry`, no `native_decide`, no axioms.

Glossary: *'awl* means the shares add up to more than 1, so they all shrink in proportion.

*Radd* means the shares add up to less than 1, so the rest goes back to the heirs.

## Build

```
lake exe export > docs/cases.json   # the website's data, from the proved code
bash tools/export_site.sh   # docs/cases.json and docs/topics.json
bash tools/ci.sh        # hashes, generated files, citations, wording lint, text round trip, audit
```

Toolchain: `leanprover/lean4:v4.35.0` (see `lean-toolchain`).

## Coming next

More heirs: grandparents, grandchildren, half-siblings through the father.

Inspired by [lean-us-law](https://github.com/lexifina/lean-us-law).

## License

Free to download and use, personally or inside your organization, under the [Solarity AI Use License](LICENSE). Selling, redistributing or publishing modified versions needs written permission from Solarity AI LLC.

---
Made by [Solarity AI](https://solarityai.com) · Always Better.
© 2026 Solarity AI LLC. Solarity AI™ and the Solarity AI logo are trademarks of Solarity AI LLC. Free to use under the [Solarity AI Use License](LICENSE); see [TRADEMARKS.md](TRADEMARKS.md).
