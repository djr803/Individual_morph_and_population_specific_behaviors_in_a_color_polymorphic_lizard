# Data dictionary

Four data files are used by the analyses reported in the manuscript: one file of
antipredator behaviour, one file of decisive male–male contests, and the two full contest
trial sheets. Each column is described below with its type, range or levels, and role in
the analysis. Columns marked *(unused)* are present in the file but not used by the
analysis script.

---

## `NEW pictus_shybold3.0_DJR.csv` — 1317 rows × 17 columns

One row per presentation of the rod (simulated predator) to one male. Provides the
**antipredator aggression** (Tables I, II, IV) and **bold/shy score** (Tables III, IV)
data, the inputs to the aggression–boldness correlations (Fig 5), and each male's
population and bib morph for the contest analyses.

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `Countresort` | int | 1–1355 | Row sort index *(unused)* |
| `Room` | text | 2 levels | Housing cage — `AE1907 (Cage 1)` / `(Cage 3)` *(unused)* |
| `ID` | int | 3–211 | **Individual lizard identity** — random-effect grouping factor. 41 males in total. IDs below 105 are northern males. |
| `BIB` | 0/1 | 0, 1 | **Bib colour morph**: 1 = yellow throat patch present, 0 = absent |
| `Population` | text | North, South | **Source population** (Muloorina = North, Innes = South). 21 northern males (9 bibbed), 20 southern males (10 bibbed). |
| `DATE` | text | 29 dates | Presentation date (DD/MM/YYYY) *(unused)* |
| `Months` | int | 1–3 | Month block of testing *(unused)* |
| `TIME` | text | 59 values | Time of presentation (HH:MM:SS); some blank *(unused)* |
| `Agro` | int | 1–2 | Raw aggression code; NA when no aggression was shown *(unused; see `Agrobin`)* |
| `Agrobin` | 0/1 | 0, 1 | **Antipredator aggression (binary)**: 1 = aggressive response, 0 = not. Response variable for Table I. No NAs (1317 presentations, about 32 per male, range 26–38). |
| `Agrobin2` | 0/1 | 0, 1 | Aggression restricted to presentations that also have a `Score` (642 NA) *(unused)* |
| `Agrobin3` | 0/1 | 0, 1 | Alternate aggression coding *(unused)* |
| `Score` | int | 0–3 | **Bold/shy score**: **0 = boldest** (does not flee, even when touched) → **3 = shyest** (flees when the rod first appears). Response variable for Table III (Poisson). Recorded on 675 presentations (about 16 per male, range 11–20); NA on the other 642. |
| `Score+1` | int | 1–4 | `Score` shifted +1 *(unused)* |
| `Scoreinvt` | int | 1–4 | Reverse-coded score (4 = boldest) *(unused)* |
| `Weights` | int | 1 | Model weights — all 1, so they have no effect on the models |
| `BibxPop` | text | 4 levels | `Population_BIB` label (e.g. `North_1`) — convenience grouping *(unused)* |

**Presentations without a score.** The 642 presentations with no `Score` still carry an
aggression record, and 44 of them record aggression (the same rate as scored
presentations). They are clustered by date: some days have no scores at all, and most of
December has few. Why no score was recorded on those presentations is not documented in
the file. All 1317 presentations are used for aggression; only the 675 scored
presentations are used for boldness and for the aggression–boldness correlations.

**Derived variables built in the script.** `Agrobins` and `Scores` are standardised
(z-scored) versions of `Agrobin` and `Score`, used in the bivariate models that give the
within-individual and between-individual correlations (Fig 5).

**Coding reminder.** Because `Score` runs 0 (bold) → 3 (shy), a *negative* correlation
between aggression and score means aggression goes with **bolder** responses.

---

## `COMPFIN.csv` — 108 rows × 14 columns

One row per male in a staged male–male contest that had a clear winner. Each contest
contributes two rows (focal and rival), so the 108 rows are 54 contests: 29 unmanipulated
and 25 colour-reversed. **Contests with no clear outcome ("no-contests") are not in this
file**; they appear only in the trial sheets described below. Provides **contest wins**
(Table V) and **contest aggression** (Table VI).

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `wot_Sort to original` | int | 1–131 | Row sort index *(unused)* |
| `wot_Date` | text | 9 dates | Contest date *(unused)* |
| `wot_Temperature` | num | 29.8–38.4 | Arena temperature (°C) at the trial *(unused)* |
| `wot_trialNO` | int | 1–65 | Contest trial number; shared by the two rows of a contest. Used only to count aggressors per contest. |
| `wot_type` | text | N, R | **Trial type**: `N` = unmanipulated, `R` = colour-reversed (bib painted over on the bibbed male and painted on to the non-bibbed male). Colour-reversed trials were always run second, so trial type is confounded with trial order. |
| `wot_ID_focal` | int | 3–154 | **Focal male identity** — random effect (crossed with rival). Matches `ID` in the behavioural file. |
| `wot_Bibbed` | 0/1 | 0, 1 | Focal male's **natural** bib morph (1 = bibbed), regardless of painted colour |
| `wot_aggressive` | 0/1 | 0, 1 | **Focal was an aggressor** (1/0). Response variable for Table VI. In a few contests both males, or neither, were aggressive. |
| `wot_winner` | 0/1 | 0, 1 | **Focal won the contest** (1/0). Response variable for Table V. The two rows of a contest are always 1 and 0. |
| `wot_length of trial (min)` | int | 1–18 | Contest duration (minutes) *(unused; duration is analysed from the trial sheets, which include no-contests)* |
| `wot_Rival ID` | int | 3–154 | **Rival male identity** — random effect (crossed with focal). Read into the script as `RivalID`. |
| `wot_winid` | int | 3–154 | ID of the winning male. Redundant with `wot_winner`; used only to check `wot_pop`. |
| `wot_pop` | text | North, South | **Not the focal male's population — do not use it as one.** It equals the population of the contest *winner* in every row (with male 104, a northern male, coded South), so it depends on the outcome. *(unused)* |
| `Total` | text | 8 codes | Grouping code `<pop><bib><type>` (e.g. `N1R`). Built from `wot_pop`, so it carries the same problem; also inconsistently typed (`SOR` with a letter O alongside `N0R` with a zero) *(unused)* |

**Population in the contest analyses.** The script ignores `wot_pop` and looks up each
male's own population from `Population` in the behavioural file, matched on `ID`.

**Mixed-population contests.** Using each male's own population, 13 of the 54 decisive
contests (7 unmanipulated, 6 colour-reversed) pair a bibbed and a non-bibbed male from
different populations.

**Random-effect note.** Focal and rival identities are **crossed**, not nested: a male can
be the focal in one row and the rival in another. In the contest-aggression model the
rival-ID variance is estimated near zero (singular fit); the fixed effects are unaffected.

---

## `pictusmalemaleDRJN.csv` — 35 rows × 14 columns (unmanipulated trials)

The full trial sheet for unmanipulated contests, **one row per contest**, including the
six no-contests that `COMPFIN.csv` leaves out. Used for the **contest-duration** analysis.

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `Temperature` | num | 29.8–35.8 | Arena temperature (°C) *(unused)* |
| `Weights` | int | 1 | All 1 *(unused)* |
| `Natural or Repainted` | text | N | Trial type; `N` throughout *(unused)* |
| `Focal` | int | 5–154 | **Bibbed male's ID.** The focal male is the bibbed male in every row. |
| `Bib` | 0/1 | 1 | Focal male's bib morph; 1 throughout *(unused)* |
| `PopulationF` | text | North, South | Focal male's population as written on the sheet *(unused; population is taken from the behavioural file)* |
| `Winner?` | text | ID or N/A | ID of the winning male; `N/A` for a no-contest *(unused; see `Win`)* |
| `Win` | num | 0, 0.5, 1 | **Bibbed (focal) male's outcome**: 1 = won, 0 = lost, 0.5 = no-contest |
| `Rival` | int | 3–153 | **Non-bibbed male's ID** |
| `PopulationR` | text | North, South | Rival male's population as written on the sheet *(unused)* |
| `coulor during trial` | 0/1 | 0 | Rival's throat colour during the trial; 0 (no bib) throughout *(unused)* |
| `aggressive male?` | text | ID, Both, N/A | ID of the aggressor; `Both` or `N/A` where there was no single aggressor *(unused)* |
| `Colour during trail of aggressor` | text | 0, 1, N/A | 1 = the aggressor was bibbed, 0 = non-bibbed *(unused)* |
| `length of trial` | int | 1–28 | **Contest duration (minutes)** |

---

## `pictusmalemaleDRJR.csv` — 31 rows × 13 columns (colour-reversed trials)

The full trial sheet for colour-reversed contests, **one row per contest**, including six
no-contests. Used for the **contest-duration** analysis. The file also has several empty
trailing columns, which the script drops.

| Column | Type | Range / levels | Description |
|---|---|---|---|
| `Temperature` | num | 32.9–38.4 | Arena temperature (°C) *(unused)* |
| `Weights` | int | 1 | All 1 *(unused)* |
| `Natural or Repainted` | text | R | Trial type; `R` throughout *(unused)* |
| `Bibbed Male (naturally)` | int | 12–154 | **ID of the naturally bibbed male** (bib painted over for this trial) |
| `Colour during trial` | 0/1 | 0 | Throat colour shown by the naturally bibbed male; 0 (no bib) throughout *(unused)* |
| `Population` | text | north, south, blank | Appears to record the winner's population; blank for no-contests *(unused)* |
| `Winner?` | text | ID or N/A | ID of the winning male; `N/A` for a no-contest *(unused; see `Winner bibbed?`)* |
| `Winner bibbed?` | num | 0, 0.5, 1 | **Refers to the colour shown during the trial, not the natural morph.** 1 = the winner was displaying a bib, i.e. the naturally **non-bibbed** male won; 0 = the naturally bibbed male won; 0.5 = no-contest. The script recodes this to "naturally bibbed male won". |
| `Non-bibbed male (Naturally)` | int | 3–153 | **ID of the naturally non-bibbed male** (bib painted on for this trial) |
| `coulor during trial` | 0/1 | 1 | Throat colour shown by the naturally non-bibbed male; 1 (bib) throughout *(unused)* |
| `aggressive male?` | text | ID, BOTH, N/A | ID of the aggressor *(unused)* |
| `Colour during trail of aggressor` | int | −1, 0, 1 | 1 = the aggressor was displaying a bib, −1 = the aggressor was displaying no bib, 0 = no single aggressor *(unused)* |
| `length of trial` | int | 1–25 | **Contest duration (minutes)** |

**Notes on the two trial sheets.**

- **Line endings.** Both files were saved with old-Mac (CR-only) line endings and a
  byte-order mark. The script normalises these on import; other software may read each
  file as a single line.
- **Matching pairs across files.** There is no pair identifier. The script builds one from
  the two male IDs (smaller ID first), which matches each colour-reversed contest to the
  unmanipulated contest between the same two males. 31 pairs were run in both trial types.
- **Derived variables built in the script.** `duration_diff` (colour-reversed minus
  unmanipulated duration), `outcome_changed` (the bibbed male's outcome differed between
  the two trials), `bib_won_then_lost` (the bibbed male won the first contest and lost or
  failed to contest the second), and `pairing` (both northern, both southern, or mixed).
