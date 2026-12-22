# What is proven

Each claim of this project, with its proof. `lake build` checks the theorems, and `bash tools/ci.sh` runs the other checks. [GitHub Actions](https://github.com/Solarity-AI/quran-in-lean/actions/workflows/lean.yml) runs both on every pull request.

Lean proves statements about the rules as they are written down here. It says nothing about the Quran itself or about which reading is right.

| Claim | Proof | State |
| --- | --- | --- |
| In all 1,944 family cases the shares add up to exactly the whole estate, in 5 schools | `distribute_sound` in `Theorems.lean` (Hanafi), `Maliki.lean`, `Shafii.lean`, `Hanbali.lean` and `Jafari.lean`, all in `QuranLean/Faraid/` | proven |
| Shares shrink ('awl) only when the fixed shares exceed the estate | `awl_only_when_over` in the Hanafi, Maliki, Shafi'i and Hanbali files | proven |
| In the Ja'fari rules shares never shrink, and a child or parent excludes every sibling | `no_awl`, `first_class_excludes_siblings` in `Jafari.lean` | proven |
| In the Maliki and Shafi'i rules nothing returns to the heirs (radd) | `no_radd` in `Maliki.lean` and `Shafii.lean` | proven |
| Textbook cases come out as written here: 12 Hanafi, 10 Shafi'i, 10 Hanbali | the `example` lines in the same files | proven |
| The text has 114 surahs and 6,236 verses, and each surah's count matches | `surah_count`, `verse_counts`, `verse_total` in `QuranLean/Text/Counts.lean` | proven |
| Every verse has Pickthall's English or a quran.com link | `english_aligned` in the same file | proven |
| The order of revelation uses every place from 1 to 114 once | `revelationOrder_perm` in `QuranLean/Text/Order.lean` | proven |
| The Arabic text is the pinned file, byte for byte | `tools/fetch_text.py --check` and `tools/check_text.py` | proven |
| Every verse a reading cites exists | `r_<id>_cites` and `topic_ok` in `QuranLean/Topics/`, and `tools/check_citations.py` | proven |
| No reading's rules demand opposite things in the same case | `r_<id>_followable` in `QuranLean/Topics/` | proven |
| The abrogation lists name real verses, hold no cycle, and follow the order of revelation except for 4 named pairs | the `suyuti_*`, `shahWaliAllah_*` and `noNaskh_*` theorems in `QuranLean/Topics/Naskh.lean` | proven |
| The wine verses follow the order of revelation in the classical staged account, and the last forbids wine in every case | `wine_in_order`, `wine_final_forbids`, `wine_followable` in the same file | proven |
| No `sorry`, no `native_decide`, no axiom declarations | `tools/audit.sh` | proven |
| The website shows the data that Lean exports | `tools/check_export.sh` compares `docs/cases.json`, `docs/topics.json` and `results/differences.csv` with a new export | proven |

## Not proven yet

| Claim | What is missing | State |
| --- | --- | --- |
| The rules written here are what each school teaches | A review by a scholar of each school; the project is a draft and has not had one | not proven |
| Each reading is a complete and fair paraphrase of its source | A 2nd reader compared each paraphrase with its source, and the site shows where they disagreed; no test can check meaning | not proven |
| The explanations of apparent tensions are complete | The site names its sources; no scholar has reviewed the selection | not proven |
| Heirs outside the 8 classes, such as grandparents and grandchildren | They are not modeled yet | not proven |
