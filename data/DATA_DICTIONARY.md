# Data dictionary

Two datasets are used by the manuscript's reported analyses. Below, each column is described
with its type, range/levels, and role in the analysis. Columns marked *(unused)* are present
in the file but not used by any reported model.

---

## `NEW pictus_shybold3.0_DJR.csv` — 1317 rows × 17 columns

One row per behavioural observation of an individual. Provides the **antipredator
aggression** (Tables I, II, IV) and **bold/shy score** (Tables III, IV) data, plus the
inputs to the behavioural-syndrome correlation (Fig 5).

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `Countresort` | int | 1–1355 | Row sort index *(unused)* |
| `Room` | text | 2 levels | Housing cage — `AE1907 (Cage 1)` / `(Cage 3)` *(unused)* |
| `ID` | int | 3–211 | **Individual lizard identity** — random-effect grouping factor. 41 males total. |
| `BIB` | 0/1 | 0, 1 | **Bib colour morph**: 1 = yellow throat patch present, 0 = absent |
| `Population` | text | North, South | **Source population** (Muloorina = North, Innes = South) |
| `DATE` | text | 29 dates | Observation date (DD/MM/YYYY) *(unused)* |
| `Months` | int | 1–3 | Month block of testing *(unused)* |
| `TIME` | text | 59 values | Time of observation (HH:MM:SS); some blank *(unused)* |
| `Agro` | int | 1–2 | Raw agonistic code (NA when not an aggression trial) *(unused; see `Agrobin`)* |
| `Agrobin` | 0/1 | 0, 1 | **Antipredator aggression (binary)**: 1 = aggressive response, 0 = not. Response variable for Table I. No NAs (1317 obs). |
| `Agrobin2` | 0/1 | 0, 1 | Alternate aggression coding (642 NA) *(unused)* |
| `Agrobin3` | 0/1 | 0, 1 | Alternate aggression coding *(unused)* |
| `Score` | int | 0–3 | **Bold/shy score**: **0 = boldest** (does not flee) → **3 = shyest**. Response variable for Table III (Poisson). 642 NA (rows that are aggression-only obs). |
| `Score+1` | int | 1–4 | `Score` shifted +1 *(unused)* |
| `Scoreinvt` | int | 1–4 | Reverse-coded score (4 = boldest) *(unused)* |
| `Weights` | int | 1 | Model weights — all 1 (present for SPSS GENLINMIXED syntax) |
| `BibxPop` | text | 4 levels | `Population_BIB` interaction label (e.g. `North_1`) — convenience grouping |

**Key derived variables built in the script:** `Agrobins` and `Scores` are standardised
(z-scored) versions of `Agrobin`/`Score` used for the bivariate between-individual
correlation (Fig 5).

**Coding reminder:** because `Score` runs 0 (bold) → 3 (shy), a *negative* correlation
between aggression and score means **more-aggressive males are bolder** — a proactive
behavioural syndrome. The manuscript methods define this coding; some Results/Discussion
sentences describe the sign the other way and should be corrected (see
`docs/MANUSCRIPT_APPRAISAL.md`).

---

## `COMPFIN.csv` — 108 rows × 14 columns

One row per male in a staged male–male contest. Each contest contributes two rows (focal +
rival). Provides **contest wins** (Table V) and **contest aggression** (Table VI).

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `wot_Sort to original` | int | 1–131 | Row sort index *(unused)* |
| `wot_Date` | text | 9 dates | Contest date *(unused)* |
| `wot_Temperature` | num | 29.8–38.4 | Enclosure temperature (°C) at trial *(unused)* |
| `wot_trialNO` | int | 1–65 | Contest trial number *(unused)* |
| `wot_type` | text | N, R | **Trial type**: `N` = unmanipulated, `R` = colour-reversed (bib painted over / added). Always run 2nd — see order-confound note in the appraisal. |
| `wot_ID_focal` | int | 3–154 | **Focal male identity** — random effect (crossed with rival) |
| `wot_Bibbed` | 0/1 | 0, 1 | Focal male's bib morph (1 = bibbed) |
| `wot_aggressive` | 0/1 | 0, 1 | **Focal was the aggressor** (1/0). Response variable for Table VI. |
| `wot_winner` | 0/1 | 0, 1 | **Focal won the contest** (1/0). Response variable for Table V. |
| `wot_length of trial (min)` | int | 1–18 | Contest duration (minutes) — used for the duration comparison |
| `wot_Rival ID` | int | 3–154 | **Rival male identity** — random effect (crossed with focal). Read into the script as `RivalID`. |
| `wot_winid` | int | 3–154 | ID of the winning male *(unused; redundant with `wot_winner`)* |
| `wot_pop` | text | North, South | Population of the contest pair |
| `Total` | text | 8 codes | Grouping code `<pop><bib><type>` (e.g. `N1R` = North, bibbed, colour-reversed) *(convenience)* |

**Random-effect note:** focal and rival identities are **crossed**, not nested — each male
appears as both focal and rival across pairings. The rival-ID variance is estimated near
zero (singular fit) given the sample size.
