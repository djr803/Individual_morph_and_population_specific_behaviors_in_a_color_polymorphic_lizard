# Individual, morph- and population-specific behaviours in a colour-polymorphic lizard

Data and analysis code for a study of individual, colour-morph and population differences
in behaviour in the Australian painted dragon, *Ctenophorus pictus*.

Male painted dragons are polymorphic for a yellow throat patch, or "bib". This study
compares bibbed and non-bibbed males from two populations, a northern one (Muloorina) and
a southern one (Innes), in three behaviours measured in captivity:

- **Antipredator aggression**: whether a male attacked a rod presented as a simulated
  predator.
- **Boldness**: the stage of the approach at which the male fled.
- **Male–male contest behaviour**: which male won, and which was the aggressor, in staged
  contests between a bibbed and a non-bibbed male, run first with natural throat colour
  and then with throat colour experimentally reversed.

---

## The data

Four files in `data/`. Every column is described in
[`data/DATA_DICTIONARY.md`](data/DATA_DICTIONARY.md).

| File | Rows | One row is | Contains |
|---|---|---|---|
| `NEW pictus_shybold3.0_DJR.csv` | 1317 | one rod presentation to one male | aggression (`Agrobin`), bold/shy score (`Score`), male `ID`, `Population`, bib morph (`BIB`) |
| `COMPFIN.csv` | 108 | one male in one decisive contest (two rows per contest) | win (`wot_winner`), aggression (`wot_aggressive`), trial type (`wot_type`), focal and rival IDs |
| `pictusmalemaleDRJN.csv` | 35 | one unmanipulated contest | outcome, duration, both males' IDs and populations |
| `pictusmalemaleDRJR.csv` | 31 | one colour-reversed contest | outcome, duration, both males' IDs |

**Sample.** 41 males: 21 northern (9 bibbed) and 20 southern (10 bibbed). Behavioural
presentations ran two to three times a week over three months. Contests were staged over
about two weeks.

### Things to know before using the data

- **Boldness is scored 0 to 3, and 0 is the boldest.** A male scoring 0 did not flee even
  when touched; a male scoring 3 fled as soon as the rod appeared. A negative correlation
  between aggression and score therefore means aggression goes with bolder responses.
- **Aggression was recorded on every presentation, boldness on about half.** All 1317
  presentations have an aggression record (about 32 per male); 675 also have a boldness
  score (about 16 per male).
- **Use each male's own population, not `wot_pop`.** In `COMPFIN.csv`, `wot_pop` records
  the population of the contest winner, so it depends on the outcome. The analysis script
  looks up each male's population from the behavioural file by `ID`.
- **Some contests pair males from different populations**: 13 of the 54 decisive contests.
- **`COMPFIN.csv` leaves out no-contests.** Trials in which neither male engaged (six per
  trial type) appear only in the two `pictusmalemale` trial sheets, which is why contest
  duration is analysed from those files.
- **`Winner bibbed?` in the colour-reversed sheet refers to the painted colour.** A value
  of 1 means the winner was displaying a bib during the trial, which is the naturally
  non-bibbed male. The script recodes it to "naturally bibbed male won".
- **The two trial sheets have old-Mac (CR-only) line endings.** The script normalises
  these on import; other software may read each file as a single line.

---

## The analysis

Everything is run in R from one script,
[`R/Pictus_behaviour_models_CLEAN.Rmd`](R/Pictus_behaviour_models_CLEAN.Rmd). Figures are
drawn by [`R/make_figures.R`](R/make_figures.R) from the files the script writes to
`output/`.

| Question | Model | Reported in |
|---|---|---|
| Does antipredator aggression differ by population and bib? | binomial GLMM, `Agrobin ~ Population * BIB + (1 \| ID)` | Tables I–II, Fig 2 |
| Does boldness differ by population and bib? | Poisson GLMM (sqrt link), `Score ~ Population * BIB + (1 \| ID)` | Table III, Fig 3 |
| Are individuals consistent over time? | repeatability (ICC) with parametric bootstrap, `rptR` | Table IV, Fig 4 |
| Are aggression and boldness correlated? | bivariate mixed models in `brms`, giving the within-individual and the between-individual correlation | Fig 5 |
| Do bibbed males win more contests, and does colour reversal change that? | binomial GLMM, bib × trial type × population, focal and rival ID as crossed random effects | Table V, Fig 7 |
| Are bibbed males more aggressive in contests? | same structure, aggression as the response | Table VI, Fig 8 |
| Does contest duration change after colour reversal? | paired comparison and linear models on the change in duration within each pair | Results text |

---

## Repository structure

```
pictus-behaviour-repo/
├── README.md
├── LICENSE                       CC-BY-4.0 (data) / MIT (code)
├── pictus-behaviour.Rproj
├── data/
│   ├── NEW pictus_shybold3.0_DJR.csv   antipredator aggression and bold/shy scores
│   ├── COMPFIN.csv                     decisive male–male contests, one row per male
│   ├── pictusmalemaleDRJN.csv          unmanipulated contest trial sheet
│   ├── pictusmalemaleDRJR.csv          colour-reversed contest trial sheet
│   └── DATA_DICTIONARY.md              column-by-column description of all files
├── R/
│   ├── Pictus_behaviour_models_CLEAN.Rmd   all models and tables
│   └── make_figures.R                      all figures
├── output/                       written by the analysis script
│   ├── agg_ind.csv                 per-male mean aggression (Fig 2)
│   ├── bold_ind.csv                per-male mean boldness score (Fig 3)
│   ├── bold_consistency.csv        which males are consistently bold or shy
│   ├── icc_reproduced.csv          repeatability estimates and contrasts (Table IV, Fig 4)
│   ├── icc_boot_diagnostics.csv    bootstrap samples used for each estimate
│   ├── cor_within_between.csv      aggression–boldness correlations (Fig 5)
│   ├── wins_contest_emm.csv        estimated win probabilities (Table V, Fig 7)
│   ├── aggression_contest_emm.csv  estimated contest aggression (Table VI, Fig 8)
│   ├── omnibus_lrt_results.csv     tests of the three-way interactions
│   └── contest_duration_final.csv  paired contest durations and outcomes
├── figures/                      300-dpi PNGs written by make_figures.R
└── docs/                         development notes
```

---

## Running the analysis

Requires **R ≥ 4.3** and a working Stan toolchain for `brms`.

```r
install.packages(c("here", "tidyverse", "lme4", "lmerTest", "emmeans", "rptR",
                   "performance", "patchwork", "brms", "effectsize"))
```

If `rptR` is not available from CRAN for your R version, install it with
`remotes::install_github("mastoffel/rptR")`.

1. Open the project through `pictus-behaviour.Rproj`. The scripts use the `here` package
   to find `data/`, `output/` and `figures/` from the repository root, so they run the
   same way whether you knit, run all chunks, or step through line by line.
2. Knit the analysis:
   ```r
   rmarkdown::render("R/Pictus_behaviour_models_CLEAN.Rmd")
   ```
3. Draw the figures:
   ```r
   source("R/make_figures.R")
   ```

**Run time.** A full run takes over an hour, almost all of it the repeatability
bootstraps (10,000 samples for each of eight models) and the four `brms` fits. Both chunks
are cached. For a quick check that everything runs, set the environment variable
`QUICK=1` before knitting; this uses a handful of bootstraps and short chains, and the
resulting numbers should not be reported.

**If you see `'data/...' does not exist in current working directory`:** the working
directory is the `R/` folder, not the repository root. Opening the `.Rproj` file fixes it.

---

## Scope

This repository covers the analyses reported in the manuscript. Other work on the same
animals (basking and thermoregulation, sexual size dimorphism, dominance rankings) is not
included.

---

## Citation

Ritchie, D. J. *Individual, morph- and population-specific behaviours in a colour-polymorphic
lizard* (*Ctenophorus pictus*). Manuscript.

If you use these data or code, please cite the paper and this repository.
