<p align="center"><a href="https://solarityai.com"><img src="docs/assets/solarity-ai-logo.png" alt="Solarity AI" height="44"></a></p>

# Quran in Lean

The inheritance shares of Surah an-Nisa (4:11, 4:12, 4:176), written in Lean 4.

Lean proves that in every one of 1,944 family cases the estate is divided exactly: nothing is lost and nothing is given twice.

Website: https://solarity-ai.github.io/quran-in-lean/

> ⚠ **Draft, not yet checked by scholars.** This is one reading: the majority Sunni reading, with Hanafi wording where the schools differ. Do not use it to divide a real estate. Ask a qualified scholar.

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
| Shares always sum to exactly 1, for all 1,944 cases | `distribute_sound` in `QuranLean/Faraid/Theorems.lean` |
| 'Awl happens only when the fixed shares exceed the estate | `awl_only_when_over` |
| 6 textbook cases (Minbariyya, both Umariyya cases, radd, 'awl, wife and son) | `examples` in the same file |

No `sorry`, no `native_decide`, no axioms.

Glossary: *'awl* means the shares add up to more than 1, so they all shrink in proportion.

*Radd* means the shares add up to less than 1, so the rest goes back to the heirs.

## Build

```
lake build              # checks every proof
lake exe export > docs/cases.json   # the website's data, from the proved code
```

Toolchain: `leanprover/lean4:v4.35.0` (see `lean-toolchain`).

## Coming next

The Ja'fari reading, then Maliki, Shafi'i and Hanbali differences, side by side.

After that: more heirs (grandparents, grandchildren, half-siblings through the father), and the full text of 114 surahs and 6,236 verses kept exactly as published.

Inspired by [lean-us-law](https://github.com/lexifina/lean-us-law).

## License

Free to download and use, personally or inside your organization, under the [Solarity AI Use License](LICENSE). Selling, redistributing or publishing modified versions needs written permission from Solarity AI LLC.

---
Made by [Solarity AI](https://solarityai.com) · Always Better.
© 2026 Solarity AI LLC. Solarity AI™ and the Solarity AI logo are trademarks of Solarity AI LLC. Free to use under the [Solarity AI Use License](LICENSE); see [TRADEMARKS.md](TRADEMARKS.md).
