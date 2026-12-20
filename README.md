# Individual, morph- and population-specific behaviours in a colour-polymorphic lizard

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.25440859.svg)](https://doi.org/10.5281/zenodo.25440859)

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
| `pictusmalemaleDRJN.csv` | 35 | one unmanipulated contest | winner, aggressor, duration, temperature, both males' IDs |
| `pictusmalemaleDRJR.csv` | 31 | one colour-reversed contest | winner, aggressor, duration, temperature, both males' IDs |
| `COMPFIN.csv` | 108 | one male in one decisive contest (two rows per contest) | the decisive contests in a second format; used as a cross-check and for contest dates |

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
- **Take each male's morph and population from the behavioural file.** In `COMPFIN.csv`,
  `wot_pop` records the population of the contest winner, so it depends on the outcome. On
  the unmanipulated trial sheet, one row (male 5 against male 31) lists the two males in
  swapped roles. The analysis script looks both up from the behavioural file by `ID`.
- **Some contests pair males from different populations**: 16 of the 66 contests (13 of
  the 54 decisive ones).
- **`COMPFIN.csv` leaves out no-contests.** Trials in which neither male engaged (six per
  trial type) appear only in the two `pictusmalemale` trial sheets, so every contest
  analysis is built from those sheets. `COMPFIN.csv` is used only as a cross-check and for
  contest dates, which the trial sheets do not record.
- **`Winner bibbed?` in the colour-reversed sheet refers to the painted colour.** A value
  of 1 means the winner was displaying a bib during the trial, which is the naturally
  non-bibbed male. The script works out the outcome from the winner's ID instead.
- **A no-contest's duration is when the trial was stopped**, not how long a contest took.
  The analysis treats it as a lower bound on the time to resolution.
- **The two trial sheets have old-Mac (CR-only) line endings.** The script normalises
  these on import; other software may read each file as a single line.

---

## The analysis

Everything is run in R in one Bayesian framework (`brms` / Stan), from one script,
[`R/Pictus_behaviour_models_BAYES.Rmd`](R/Pictus_behaviour_models_BAYES.Rmd). Figures are
drawn by [`R/make_figures_BAYES.R`](R/make_figures_BAYES.R) from the files the script writes
to `output/`.

| Question | Model |
|---|---|
| Do antipredator aggression and boldness differ by population and bib morph? | one joint model: aggression as binary, bold/shy score as ordinal, each with population × bib and test date, and a random intercept per male for each trait |
| Are individuals consistent, and do the two traits go together? | from the same model: repeatability of each trait and the between-individual correlation; two further fits let these differ by population or by morph |
| Who wins a decisive contest, and does colour reversal change that? | Bernoulli model, one row per contest: did the bibbed male win, by trial type, with random effects for the bibbed male, the non-bibbed male and the pair |
| Does arena temperature affect who wins? | the same model with arena temperature added, either as is or centred within each trial type (colour-reversed trials were hotter); also fitted to the aggressor |
| How fast do contests resolve, and in whose favour? | Weibull time-to-event models with no-contests censored, for any resolution and for a win by each morph |
| Which contests end as no-contests? | Bernoulli model of no-contest by trial type and population, with male effects |
| Which male is the aggressor? | Bernoulli model among contests with a single aggressor |

All contest analyses use one row per contest, built from the two trial sheets, with each
male's morph and population taken from the behavioral file.

---

## Repository structure

```
pictus-behaviour-repo/
├── README.md
├── LICENSE                       CC-BY-4.0 (data) / MIT (code)
├── pictus-behaviour.Rproj
├── data/
│   ├── NEW pictus_shybold3.0_DJR.csv   antipredator aggression and bold/shy scores
│   ├── pictusmalemaleDRJN.csv          unmanipulated contest trial sheet
│   ├── pictusmalemaleDRJR.csv          colour-reversed contest trial sheet
│   ├── COMPFIN.csv                     decisive contests, one row per male (cross-check, dates)
│   └── DATA_DICTIONARY.md              column-by-column description of all files
├── R/
│   ├── Pictus_behaviour_models_BAYES.Rmd   all models and estimates
│   └── make_figures_BAYES.R                all figures
├── output/                       written by the analysis script
│   ├── behaviour_group_estimates.csv        aggression and boldness by population and morph
│   ├── behaviour_contrasts.csv              differences between groups
│   ├── behaviour_individual_means.csv       per-male raw means
│   ├── repeatability_and_correlation.csv    repeatability and between-individual correlation
│   ├── contests_one_row.csv                 the contest dataset, one row per contest
│   ├── contest_win_estimates.csv            who wins, including sensitivity and temperature models
│   ├── contest_temperature_descriptives.csv temperature by trial type and outcome; temperature vs date
│   ├── contest_temperature_curve.csv        predicted win probability across arena temperature
│   ├── contest_other_estimates.csv          time to resolution, no-contests, aggressor
│   ├── contest_per_male.csv                 each male's contest record
│   ├── contest_pair_transitions.csv         outcome of first and second meeting, per pair
│   ├── contest_vs_antipredator.csv          contest success against antipredator traits
│   └── fits/                                cached model fits (large; not tracked in git)
├── figures/                      300-dpi PNGs written by make_figures_BAYES.R
└── docs/                         development notes
```

---

## Running the analysis

Requires **R ≥ 4.3** and a working C++ toolchain for Stan (see the `brms` installation notes).

```r
install.packages(c("here", "tidyverse", "brms", "patchwork"))
```

1. Open the project through `pictus-behaviour.Rproj`. The scripts use the `here` package
   to find `data/`, `output/` and `figures/` from the repository root.
2. Knit the analysis:
   ```r
   rmarkdown::render("R/Pictus_behaviour_models.Rmd")
   ```
3. Draw the figures:
   ```r
   source("R/make_figures.R")
   ```

**Run time.** The script fits about twenty models. Most of the time is spent compiling them
(a minute or two each); sampling is quick. Fitted models are cached in `output/fits/`, so a
second run is fast. Delete that folder to refit from scratch. For a quick check that
everything runs, set the environment variable `QUICK=1` before knitting; this uses short
chains, and the resulting numbers should not be reported.

**If you see `'data/...' does not exist in current working directory`:** the working
directory is the `R/` folder, not the repository root. Opening the `.Rproj` file fixes it.

---

## Scope

This repository covers the analyses reported in the manuscript. Other work on the same
animals (basking and thermoregulation, sexual size dimorphism, dominance rankings) is not
included.

---

## Citation

## Citation

If you use these data or code, please cite both the paper and the archived dataset:

- Ritchie, D. J., Friesen, C. R., et al. *Individual, morph- and population-specific
  behaviours in a colour-polymorphic lizard* (*Ctenophorus pictus*). Behavioral Ecology
  and Sociobiology (in review).
- Ritchie, D. J., Friesen, C. R., & Chatham, S. (2026). Data and code for: Individual,
  morph- and population-specific behaviours in a colour-polymorphic lizard [Data set].
  Zenodo. https://doi.org/10.5281/zenodo.25440859

## Bonus jokes

Fun fact: with five punctuation marks, a lizard can create a massive earworm.

, , , , , chameleon.... 