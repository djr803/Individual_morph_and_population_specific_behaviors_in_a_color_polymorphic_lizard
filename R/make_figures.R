# =============================================================================
#  make_figures.R
#  Ctenophorus pictus behaviour study — figure generation (ggplot2)
#
#  Regenerates every manuscript figure from the analysis outputs in output/.
#  Run AFTER knitting R/Pictus_behaviour_models_CLEAN.Rmd (which writes the
#  output/*.csv files this script reads), OR on the output/ files shipped in
#  the repository.
#
#  Usage:
#    - Open the project via pictus-behaviour.Rproj, then:
#        source("R/make_figures.R")
#    - Figures are written to figures/ as 300-dpi PNGs.
#
#  To ALTER a figure: edit the block for that figure below. Shared colours,
#  sizes and the base theme are defined once in the SETTINGS section so a
#  single change propagates to every panel.
# =============================================================================

library(here)
library(tidyverse)
library(patchwork)

# ---- SETTINGS (edit these to restyle every figure) --------------------------
COL_NORTH <- "#C0392B"   # Northern population
COL_SOUTH <- "#E67E22"   # Southern population
COL_MS    <- "#C0392B"   # manuscript reference point (Fig 5)
COL_MCMC  <- "#2C3E50"   # this re-analysis point (Fig 5)
POP_COLS  <- c(North = COL_NORTH, South = COL_SOUTH,
               Northern = COL_NORTH, Southern = COL_SOUTH)

FIG_DPI    <- 300
POINT_SIZE <- 2.6
LINE_SIZE  <- 0.9

# Base theme: clean, publication-style. Change once, applies everywhere.
theme_pictus <- theme_classic(base_size = 12) +
  theme(
    plot.title      = element_text(face = "plain", size = 13),
    plot.tag        = element_text(face = "bold", size = 15),
    axis.title      = element_text(size = 12),
    legend.position = "none",
    strip.background = element_blank(),
    strip.text      = element_text(face = "plain", size = 12, hjust = 0)
  )
theme_set(theme_pictus)

FIG_DIR <- here::here("figures")
OUT_DIR <- here::here("output")
dir.create(FIG_DIR, showWarnings = FALSE)

# Helper: read an output CSV by name
rd <- function(f) readr::read_csv(file.path(OUT_DIR, f), show_col_types = FALSE)

# =============================================================================
#  FIG 2 — Antipredator aggression by population x bib (+ individual scores)
# =============================================================================
agg_ind <- rd("agg_ind.csv") %>%
  mutate(group = factor(paste(Population, ifelse(BIB == 1, "Bib", "NBib")),
                        levels = c("North NBib", "North Bib",
                                   "South NBib", "South Bib")))

f2a <- ggplot(agg_ind, aes(group, mean_agg, fill = Population, colour = Population)) +
  geom_violin(alpha = 0.25, colour = NA, scale = "width") +
  geom_boxplot(width = 0.25, fill = "white", outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 1.6, alpha = 0.7) +
  scale_fill_manual(values = POP_COLS) +
  scale_colour_manual(values = POP_COLS) +
  labs(x = NULL, y = "Mean aggression probability",
       title = "Antipredator aggression by population \u00d7 bib", tag = "a")

agg_rank <- agg_ind %>% arrange(Population, mean_agg) %>%
  group_by(Population) %>% mutate(rank = row_number()) %>% ungroup() %>%
  arrange(Population, rank) %>% mutate(x = row_number())

f2b <- ggplot(agg_rank, aes(x, mean_agg, colour = Population)) +
  geom_point(size = POINT_SIZE) +
  scale_colour_manual(values = POP_COLS, name = NULL) +
  labs(x = "Individual (ranked)", y = "Mean aggression probability",
       title = "Individual aggression scores", tag = "b") +
  theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))

fig2 <- f2a/f2b
fig2

ggsave(file.path(FIG_DIR, "fig2_aggression.png"), fig2,
       width = 11, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 3 — Bold/shy score by population x bib (+ individual scores)
#  Note: Score 0 = boldest, 3 = shyest. Global mean line drawn on panel b.
# =============================================================================
bold_ind <- rd("bold_ind.csv") %>%
  mutate(group = factor(paste(Population, ifelse(BIB == 1, "Bib", "NBib")),
                        levels = c("North NBib", "North Bib",
                                   "South NBib", "South Bib")))
global_bold <- mean(bold_ind$mean_bold, na.rm = TRUE)

f3a <- ggplot(bold_ind, aes(group, mean_bold, fill = Population, colour = Population)) +
  geom_violin(alpha = 0.25, colour = NA, scale = "width") +
  geom_boxplot(width = 0.25, fill = "white", outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 1.6, alpha = 0.7) +
  scale_fill_manual(values = POP_COLS) +
  scale_colour_manual(values = POP_COLS) +
  labs(x = NULL, y = "Mean boldness score",
       title = "Boldness by population \u00d7 bib", tag = "a")

bold_rank <- bold_ind %>% arrange(Population, mean_bold) %>%
  group_by(Population) %>% mutate(rank = row_number()) %>% ungroup() %>%
  arrange(Population, rank) %>% mutate(x = row_number())

f3b <- ggplot(bold_rank, aes(x, mean_bold, colour = Population)) +
  geom_hline(yintercept = global_bold, linetype = "dashed", colour = "black") +
  geom_point(size = POINT_SIZE) +
  scale_colour_manual(values = POP_COLS, name = NULL) +
  labs(x = "Individual (ranked)", y = "Mean boldness score",
       title = "Individual boldness scores", tag = "b") +
  theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))

fig3 <- f3a/f3b
fig3

ggsave(file.path(FIG_DIR, "fig3_boldness.png"), fig3,
       width = 11, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 4 — Repeatability (ICC, link scale): by population and by bib
# =============================================================================
# Greyscale palette + shapes to match the published two-panel forest layout.
# Each panel shows the two group estimates plus their Contrast (difference of the
# bootstrap distributions). The x-axis is fixed to span negative values, because
# the Aggression Bibbed - Non-bibbed contrast is clearly < 0.
GREY_DARK  <- "grey35"    # first group (Northern / Bibbed)
GREY_LIGHT <- "grey65"    # second group (Southern / Non-bibbed)
COL_CONTR  <- "black"     # contrast diamond
XLIM_ICC   <- c(-0.55, 0.55)

icc <- rd("icc_reproduced.csv") %>%
  mutate(Trait = recode(Trait, Boldness = "Bold/Shy"),
         Trait = factor(Trait, levels = c("Aggression", "Bold/Shy")))

# --- helper: one panel (population OR bib) --------------------------------------
icc_panel <- function(df, g1, g2, tag) {
  df <- df %>%
    mutate(Group = factor(Group, levels = c(g2, g1, "Contrast")))
  cols   <- setNames(c(GREY_DARK, GREY_LIGHT, COL_CONTR), c(g1, g2, "Contrast"))
  shapes <- setNames(c(if (tag == "A") 15 else 16,   # g1: square (pop) / circle (bib)
                       if (tag == "A") 16 else 15,   # g2: circle (pop) / square (bib)
                       18),                           # contrast: diamond
                     c(g1, g2, "Contrast"))
  dodge <- position_dodge(width = 0.6)
  ggplot(df, aes(ICC, Trait, colour = Group, shape = Group, group = Group)) +
    geom_vline(xintercept = 0, linetype = "dotted", colour = "grey20") +
    geom_errorbarh(aes(xmin = LCL, xmax = UCL), height = 0,
                   linewidth = LINE_SIZE, position = dodge) +
    geom_point(size = POINT_SIZE + 1, position = dodge) +
    scale_colour_manual(values = cols, breaks = c(g1, g2, "Contrast"), name = NULL) +
    scale_shape_manual(values = shapes, breaks = c(g1, g2, "Contrast"), name = NULL) +
    scale_x_continuous(limits = XLIM_ICC, breaks = seq(-0.5, 0.5, 0.25)) +
    labs(x = "Repeatability", y = NULL, tag = tag) +
    theme(legend.position = "bottom",
          plot.tag = element_text(face = "bold"),
          plot.tag.position = c(0.14, 0.97))
}

fig4A <- icc_panel(filter(icc, facet == "By population"),
                   "Northern", "Southern", "A")
fig4B <- icc_panel(filter(icc, facet == "By bib"),
                   "Bibbed", "Non-bibbed", "B")

fig4 <- fig4A / fig4B
fig4

ggsave(file.path(FIG_DIR, "fig4_repeatability.png"), fig4,
       width = 8, height = 7, dpi = FIG_DPI)

# =============================================================================
#  FIG 5 — Behavioural syndrome: between-individual aggression <-> boldness
#  Score coding (0 = bold): negative correlation => aggressive males BOLDER.
# =============================================================================
# Prefer the file written by the .Rmd (cor_between_individual.csv, whichever of
# brms / MCMCglmm you ran); fall back to the shipped mcmcglmm_cor.csv.
cor_file <- here::here("output", "cor_between_individual.csv")
if (!file.exists(cor_file)) stop("cor_between_individual.csv not found")
cor_df <- read_csv(cor_file)

# harmonise column names (brms export uses LCI/UCI; some files use LCL/UCL)
if (!"LCI" %in% names(cor_df)) cor_df <- rename(cor_df, LCI = LCL, UCI = UCL)
if (!"r" %in% names(cor_df) && "Estimate" %in% names(cor_df)) cor_df <- rename(cor_df, r = Estimate)

# split the Group column (Global, North_Bib, North_NoBib, South_Bib, South_NoBib)
# into a region (row) and a type (Bibbed / Non-Bibbed / Global)
cor_df <- cor_df %>%
  mutate(
    region = case_when(
      str_detect(Group, "^North") ~ "Northern",
      str_detect(Group, "^South") ~ "Southern",
      TRUE ~ "Global"
    ),
    type = case_when(
      str_detect(Group, "NoBib") ~ "Non-Bibbed",
      str_detect(Group, "_Bib")  ~ "Bibbed",
      TRUE ~ "Global"
    ),
    region = factor(region, levels = c("Southern", "Northern", "Global")),
    type   = factor(type,   levels = c("Bibbed", "Non-Bibbed", "Global"))
  ) %>%
  # small vertical offset so Bibbed/Non-Bibbed don't overlap within a region row
  mutate(y_num = as.numeric(region) + case_when(
    type == "Bibbed"     ~  0.12,
    type == "Non-Bibbed" ~ -0.12,
    TRUE                 ~  0
  ))
cor_df <- cor_df %>%
  mutate(across(c(r, LCI, UCI), ~ ifelse(abs(.x) < 1e-8, 0, .x)))

fig5 <- ggplot(cor_df, aes(x = r, y = y_num)) +
  geom_vline(xintercept = 0, linetype = "dotted", colour = "grey30") +
  geom_errorbarh(aes(xmin = LCI, xmax = UCI, colour = type),
                 height = 0, linewidth = LINE_SIZE) +
  geom_point(aes(colour = type, shape = type), size = POINT_SIZE + 1) +
  scale_y_continuous(breaks = 1:3, labels = levels(cor_df$region),
                     limits = c(0.5, 3.5), expand = c(0, 0)) +
  scale_x_continuous(limits = c(-0.9, 0.3),breaks = seq(-0.9, 0.3, 0.3),labels = scales::label_number(accuracy = 0.1))+
  scale_colour_manual(values = c(Bibbed = "grey40", `Non-Bibbed` = "grey70", Global = "black"),
                      name = NULL) +
  scale_shape_manual(values = c(Bibbed = 16, `Non-Bibbed` = 17, Global = 15),
                     name = NULL) +
  labs(x = "Correlation Coefficient", y = NULL) +
  theme_classic(base_size = 14) +
  theme(legend.position = "bottom")

fig5

ggsave(file.path(FIG_DIR, "fig5_correlation.png"), fig5,
       width = 8, height = 5.2, dpi = FIG_DPI)

# =============================================================================
#  FIG 7 — Contest success of bibbed males (N vs R trials, by population)
# =============================================================================
wins <- rd("wins_obs.csv") %>%
  mutate(
    Trial = recode(wot_type, N = "Unmanipulated", R = "Colour-reversed"),
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(wot_pop, levels = c("North", "South")),
    BibStatus = factor(ifelse(wot_Bibbed == 1, "Bibbed", "Non-Bibbed"),
                       levels = c("Bibbed", "Non-Bibbed"))
  )
panel_labels <- tibble(
  Trial = factor(c("Unmanipulated", "Colour-reversed"), levels = levels(wins$Trial)),
  label = c("A", "B")
)
sig_df <- tibble(
  Trial = factor(c("Unmanipulated", "Unmanipulated", "Colour-reversed", "Colour-reversed"),
                 levels = levels(wins$Trial)),
  Population = c("North", "South", "North", "South"),
  xmin = c(1 - 0.1, 2 - 0.1, 1 - 0.1, 2 - 0.1),
  xmax = c(1 + 0.1, 2 + 0.1, 1 + 0.1, 2 + 0.1),
  y_position = c(0.95, 0.95, 0.95, 0.95),
  annotation = c("N.S", "P < 0.05", "N.S", "P < 0.05")
)

fig7 <- ggplot(wins, aes(x = Population, y = mean, colour = BibStatus, shape = BibStatus)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_pointrange(
    aes(ymin = pmax(0, mean - se), ymax = pmin(1, mean + se)),
    position = position_dodge(width = 0.4),
    linewidth = LINE_SIZE, size = POINT_SIZE * 0.6, fatten = 3
  ) +
  geom_signif(
    data = sig_df,
    aes(xmin = xmin, xmax = xmax, y_position = y_position, annotations = annotation),
    manual = TRUE, inherit.aes = FALSE, colour = "black", tip_length = 0.02, textsize = 3.3
  ) +
  geom_text(data = panel_labels, aes(x = -Inf, y = Inf, label = label),
            inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, size = 6) +
  scale_colour_manual(values = c(Bibbed = "black", `Non-Bibbed` = "grey55"), name = NULL) +
  scale_shape_manual(values = c(Bibbed = 18, `Non-Bibbed` = 16), name = NULL) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
  facet_wrap(~Trial, ncol = 1) +
  labs(x = NULL, y = "GLMM estimated mean contest success") +
  theme_bw(base_size = 14) +
  theme(
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 1),
    panel.grid = element_blank(),
    strip.text = element_blank(),
    strip.background = element_blank(),
    panel.spacing = unit(1, "lines"),
    legend.position = "bottom",
    legend.title = element_blank()
  )
fig7

ggsave(file.path(FIG_DIR, "fig7_wins.png"), fig7,
       width = 9, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 8 — Contest aggression by bib morph, population and trial type (Table VI)
# =============================================================================
emm <- rd("aggression_contest_emm.csv") %>%
  mutate(
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(Population, levels = c("North", "South")),
    BibStatus = factor(Morph, levels = c("Bibbed", "Non-bibbed")))

panel_labels8 <- tibble(
  Trial = factor(c("Unmanipulated", "Colour-reversed"), levels = levels(emm$Trial)),
  label = c("A", "B"))

sig_df8 <- tibble(
  Trial = factor(c("Unmanipulated", "Unmanipulated", "Colour-reversed", "Colour-reversed"),
                 levels = levels(emm$Trial)),
  Population = c("North", "South", "North", "South"),
  xmin = c(1 - 0.1, 2 - 0.1, 1 - 0.1, 2 - 0.1),
  xmax = c(1 + 0.1, 2 + 0.1, 1 + 0.1, 2 + 0.1),
  y_position = c(0.95, 0.95, 0.95, 0.95),
  annotation = c("N.S", "P < 0.05", "N.S", "P < 0.05")
)

fig8 <- ggplot(emm, aes(x = Population, y = prob, colour = BibStatus, shape = BibStatus)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_pointrange(
    aes(ymin = asymp.LCL, ymax = asymp.UCL),
    position = position_dodge(width = 0.4),
    linewidth = LINE_SIZE, size = POINT_SIZE * 0.6, fatten = 3
  ) +
  geom_signif(
    data = sig_df8,
    aes(xmin = xmin, xmax = xmax, y_position = y_position, annotations = annotation),
    manual = TRUE, inherit.aes = FALSE, colour = "black", tip_length = 0.02, textsize = 3.3
  ) +
  geom_text(data = panel_labels8, aes(x = -Inf, y = Inf, label = label),
            inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, size = 6) +
  scale_colour_manual(values = c(Bibbed = "black", `Non-bibbed` = "grey55"), name = NULL) +
  scale_shape_manual(values = c(Bibbed = 18, `Non-bibbed` = 16), name = NULL) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
  facet_wrap(~Trial, ncol = 1) +
  labs(x = NULL, y = "Estimated proportion aggressive") +
  theme_bw(base_size = 14) +
  theme(
    panel.border = element_rect(colour = "black", fill = NA, linewidth = 1),
    panel.grid = element_blank(),
    strip.text = element_blank(),
    strip.background = element_blank(),
    panel.spacing = unit(1, "lines"),
    legend.position = "bottom",
    legend.title = element_blank()
  )
fig8

ggsave(file.path(FIG_DIR, "fig8_aggression.png"), fig8,
       width = 11, height = 4.6, dpi = FIG_DPI)

message("All figures written to ", FIG_DIR)



NEWER version? # =============================================================================
#  make_figures.R
#  Ctenophorus pictus behaviour study — figure generation (ggplot2)
#
#  Regenerates every manuscript figure from the analysis outputs in output/.
#  Run AFTER knitting R/Pictus_behaviour_models_CLEAN.Rmd (which writes the
#  output/*.csv files this script reads), OR on the output/ files shipped in
#  the repository.
#
#  Usage:
#    - Open the project via pictus-behaviour.Rproj, then:
#        source("R/make_figures.R")
#    - Figures are written to figures/ as 300-dpi PNGs.
#
#  To ALTER a figure: edit the block for that figure below. Shared colours,
#  sizes, themes and label/significance helpers are defined once in the
#  SETTINGS section so a single change propagates to every panel.
# =============================================================================

library(here)
library(tidyverse)
library(patchwork)
library(ggsignif)

# =============================================================================
#  SETTINGS — edit these once; every figure below inherits the change
# =============================================================================

# ---- sizing -------------------------------------------------------------
FIG_DPI    <- 300
BASE_SIZE  <- 14     # used by every theme in this script
POINT_SIZE <- 2.6
LINE_SIZE  <- 0.9

# ---- population colours: orange/red is used EXCLUSIVELY to encode
# population identity (North/South), everywhere it appears in the paper
# (Figs 2, 3, 4a). It is never reused for bib morph or as a reference colour.
COL_NORTH <- "#C0392B"
COL_SOUTH <- "#E67E22"
COL_MS    <- "#C0392B"   # manuscript reference point (Fig 5)
COL_MCMC  <- "#2C3E50"   # this re-analysis point (Fig 5)
POP_COLS  <- c(North = COL_NORTH, South = COL_SOUTH,
               Northern = COL_NORTH, Southern = COL_SOUTH)

# ---- greyscale palette: grey is used EXCLUSIVELY to encode bib morph
# (Bibbed/Non-Bibbed), everywhere it appears (Figs 4b, 5, 7, 8). Black is
# reserved for reference/contrast/global markers ONLY (Fig 4 Contrast
# diamond, Fig 5 Global square) and is never assigned to Bibbed or
# Non-Bibbed directly, so it always reads as "the reference," not "a group."
GREY_DARK  <- "grey30"   # Bibbed
GREY_LIGHT <- "grey65"   # Non-Bibbed
COL_CONTR  <- "black"    # reference / contrast / global only

# ---- Bibbed / Non-Bibbed colours + shapes (Figs 7-8) ----------------------
# NOTE: "Non-Bibbed" (capital B) is the canonical spelling used everywhere
# below, so Fig 7 and Fig 8 can share one scale definition. If a CSV stores
# "Non-bibbed" (lowercase b), it is re-levelled to match at read-in.
BIB_COLS   <- c(Bibbed = GREY_DARK, `Non-Bibbed` = GREY_LIGHT)
BIB_SHAPES <- c(Bibbed = 18,        `Non-Bibbed` = 16)

# ---- base theme: clean, publication-style ----------------------------------
theme_pictus <- theme_classic(base_size = BASE_SIZE) +
  theme(
    plot.title        = element_text(face = "plain", size = BASE_SIZE + 1),
    plot.tag          = element_text(face = "bold", size = BASE_SIZE + 3),
    axis.title        = element_text(size = BASE_SIZE),
    legend.position   = "none",
    strip.background  = element_blank(),
    strip.text        = element_text(face = "plain", size = BASE_SIZE, hjust = 0)
  )
theme_set(theme_pictus)

# ---- boxed variant: full panel border, no strip, bottom legend ------------
# Used by any figure with a rectangular frame around each panel
# (dodged point-range panels, forest plots with a border, etc.)
theme_pictus_boxed <- theme_pictus +
  theme(
    panel.border      = element_rect(colour = "black", fill = NA, linewidth = 1),
    panel.grid        = element_blank(),
    strip.text        = element_blank(),
    strip.background  = element_blank(),
    panel.spacing     = unit(1, "lines"),
    legend.position   = "bottom",
    legend.title      = element_blank()
  )

FIG_DIR <- here::here("figures")
OUT_DIR <- here::here("output")
dir.create(FIG_DIR, showWarnings = FALSE)

# Helper: read an output CSV by name
rd <- function(f) readr::read_csv(file.path(OUT_DIR, f), show_col_types = FALSE)

# ---- helper: panel tag tibble (A, B, C ... one per facet level) -----------
# facet_var_name: name of the faceting column as a string (e.g. "Trial")
# levels_in_order: character vector giving facet level order top-to-bottom
make_panel_labels <- function(facet_var_name, levels_in_order) {
  tibble(!!facet_var_name := factor(levels_in_order, levels = levels_in_order),
         label = LETTERS[seq_along(levels_in_order)])
}

# ---- helper: significance-bracket tibble for a 2-population x N-facet grid
# facet_var_name / levels_in_order: as above
# annotations: character vector, ordered North,South within each facet in turn
#   e.g. for 2 facets: c(facet1_North, facet1_South, facet2_North, facet2_South)
# dodge_width: must match the position_dodge(width = ...) used in the plot
make_sig_df <- function(facet_var_name, levels_in_order, annotations,
                        y_position = 0.95, dodge_width = 0.4) {
  half <- dodge_width / 2
  n_facets <- length(levels_in_order)
  tibble(
    !!facet_var_name := factor(rep(levels_in_order, each = 2), levels = levels_in_order),
    Population = rep(c("North", "South"), times = n_facets),
    xmin       = rep(c(1 - half, 2 - half), times = n_facets),
    xmax       = rep(c(1 + half, 2 + half), times = n_facets),
    y_position = y_position,
    annotation = annotations
  )
}

# ---- helper: a standard dodged point-range + signif + tag panel -----------
# Builds the shared skeleton used by Fig 7 and Fig 8, so the two figures
# stay visually identical apart from their data, y-variable and axis label.
build_dodge_pointrange_fig <- function(df, y_var, ymin_var, ymax_var,
                                       y_lab, panel_labels, sig_df,
                                       facet_var = "Trial",
                                       dodge_width = 0.4) {
  ggplot(df, aes(x = Population, y = .data[[y_var]],
                 colour = BibStatus, shape = BibStatus)) +
    geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
    geom_pointrange(
      aes(ymin = .data[[ymin_var]], ymax = .data[[ymax_var]]),
      position = position_dodge(width = dodge_width),
      linewidth = LINE_SIZE, size = POINT_SIZE * 0.6, fatten = 3
    ) +
    geom_signif(
      data = sig_df,
      aes(xmin = xmin, xmax = xmax, y_position = y_position, annotations = annotation),
      manual = TRUE, inherit.aes = FALSE, colour = "black",
      tip_length = 0.02, textsize = 3.3
    ) +
    geom_text(data = panel_labels, aes(x = -Inf, y = Inf, label = label),
              inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, size = 6) +
    scale_colour_manual(values = BIB_COLS, name = NULL) +
    scale_shape_manual(values = BIB_SHAPES, name = NULL) +
    scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
    facet_wrap(vars(.data[[facet_var]]), ncol = 1) +
    labs(x = NULL, y = y_lab) +
    theme_pictus_boxed
}

# =============================================================================
#  FIG 2 — Antipredator aggression by population x bib (+ individual scores)
# =============================================================================
agg_ind <- rd("agg_ind.csv") %>%
  mutate(group = factor(paste(Population, ifelse(BIB == 1, "Bib", "NBib")),
                        levels = c("North NBib", "North Bib",
                                   "South NBib", "South Bib")))

f2a <- ggplot(agg_ind, aes(group, mean_agg, fill = Population, colour = Population)) +
  geom_violin(alpha = 0.25, colour = NA, scale = "width") +
  geom_boxplot(width = 0.25, fill = "white", outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 1.6, alpha = 0.7) +
  scale_fill_manual(values = POP_COLS) +
  scale_colour_manual(values = POP_COLS) +
  labs(x = NULL, y = "Aggression probability", tag = "A")

agg_rank <- agg_ind %>% arrange(Population, mean_agg) %>%
  group_by(Population) %>% mutate(rank = row_number()) %>% ungroup() %>%
  arrange(Population, rank) %>% mutate(x = row_number())

f2b <- ggplot(agg_rank, aes(x, mean_agg, colour = Population)) +
  geom_point(size = POINT_SIZE) +
  scale_colour_manual(values = POP_COLS, name = NULL) +
  labs(x = "Individual (ranked)", y = "Aggression probability", tag = "B") +
  theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))

fig2 <- f2a / f2b
fig2

ggsave(file.path(FIG_DIR, "fig2_aggression.png"), fig2,
       width = 7, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 3 — Bold/shy score by population x bib (+ individual scores)
#  Note: Score 0 = boldest, 3 = shyest. Global mean line drawn on panel b.
# =============================================================================
bold_ind <- rd("bold_ind.csv") %>%
  mutate(group = factor(paste(Population, ifelse(BIB == 1, "Bib", "NBib")),
                        levels = c("North NBib", "North Bib",
                                   "South NBib", "South Bib")))
global_bold <- mean(bold_ind$mean_bold, na.rm = TRUE)

f3a <- ggplot(bold_ind, aes(group, mean_bold, fill = Population, colour = Population)) +
  geom_violin(alpha = 0.25, colour = NA, scale = "width") +
  geom_boxplot(width = 0.25, fill = "white", outlier.shape = NA) +
  geom_jitter(width = 0.08, size = 1.6, alpha = 0.7) +
  scale_fill_manual(values = POP_COLS) +
  scale_colour_manual(values = POP_COLS) +
  labs(x = NULL, y = "Mean boldness score", tag = "A")

bold_rank <- bold_ind %>% arrange(Population, mean_bold) %>%
  group_by(Population) %>% mutate(rank = row_number()) %>% ungroup() %>%
  arrange(Population, rank) %>% mutate(x = row_number())

f3b <- ggplot(bold_rank, aes(x, mean_bold, colour = Population)) +
  geom_hline(yintercept = global_bold, linetype = "dashed", colour = "black") +
  geom_point(size = POINT_SIZE) +
  scale_colour_manual(values = POP_COLS, name = NULL) +
  labs(x = "Individual (ranked)", y = "Mean boldness score", tag = "B") +
  theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))

fig3 <- f3a / f3b
fig3

ggsave(file.path(FIG_DIR, "fig3_boldness.png"), fig3,
       width = 7, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 4 — Repeatability (ICC, link scale): by population and by bib
# =============================================================================
# Two-panel forest layout. Each panel shows the two group estimates plus
# their Contrast (difference of the bootstrap distributions). The x-axis is
# fixed to span negative values, because the Aggression Bibbed - Non-bibbed
# contrast is clearly < 0.
#
# Colour rule (kept consistent across the whole paper): panel A groups by
# POPULATION, so it uses POP_COLS (orange/red), same as Figs 2-3. Panel B
# groups by BIB MORPH, so it uses the shared grey palette (GREY_DARK /
# GREY_LIGHT), same as Figs 5, 7, 8. In both panels the Contrast marker is
# COL_CONTR (black) — reserved everywhere for reference/contrast, never for
# a population or morph itself.
XLIM_ICC <- c(-0.55, 0.55)

icc <- rd("icc_reproduced.csv") %>%
  mutate(Trait = recode(Trait, Boldness = "Bold/Shy"),
         Trait = factor(Trait, levels = c("Aggression", "Bold/Shy")))

# --- helper: one panel (population OR bib) ----------------------------------
# pal: named vector giving the two group colours, e.g. POP_COLS or
#      c(GREY_DARK, GREY_LIGHT) named to match g1/g2
icc_panel <- function(df, g1, g2, tag, pal) {
  df <- df %>%
    mutate(Group = factor(Group, levels = c(g2, g1, "Contrast")))
  cols   <- c(setNames(pal[c(g1, g2)], c(g1, g2)), Contrast = COL_CONTR)
  shapes <- setNames(c(if (tag == "A") 15 else 16,   # g1: square (pop) / circle (bib)
                       if (tag == "A") 16 else 15,   # g2: circle (pop) / square (bib)
                       18),                           # contrast: diamond
                     c(g1, g2, "Contrast"))
  dodge <- position_dodge(width = 0.6)
  ggplot(df, aes(ICC, Trait, colour = Group, shape = Group, group = Group)) +
    geom_vline(xintercept = 0, linetype = "dotted", colour = "grey20") +
    geom_errorbarh(aes(xmin = LCL, xmax = UCL), height = 0,
                   linewidth = LINE_SIZE, position = dodge) +
    geom_point(size = POINT_SIZE + 1, position = dodge) +
    scale_colour_manual(values = cols, breaks = c(g1, g2, "Contrast"), name = NULL) +
    scale_shape_manual(values = shapes, breaks = c(g1, g2, "Contrast"), name = NULL) +
    scale_x_continuous(limits = XLIM_ICC, breaks = seq(-0.5, 0.5, 0.25)) +
    labs(x = "Repeatability", y = NULL, tag = tag) +
    theme(legend.position = "bottom",
          plot.tag = element_text(face = "bold"),
          plot.tag.position = c(0.14, 0.97))
}

fig4A <- icc_panel(filter(icc, facet == "By population"),
                   "Northern", "Southern", "A", pal = POP_COLS)
fig4B <- icc_panel(filter(icc, facet == "By bib"),
                   "Bibbed", "Non-bibbed", "B",
                   pal = c(Bibbed = GREY_DARK, `Non-bibbed` = GREY_LIGHT))

fig4 <- fig4A / fig4B
fig4

ggsave(file.path(FIG_DIR, "fig4_repeatability.png"), fig4,
       width = 8, height = 7, dpi = FIG_DPI)

# =============================================================================
#  FIG 5 — Behavioural syndrome: between-individual aggression <-> boldness
#  Score coding (0 = bold): negative correlation => aggressive males BOLDER.
# =============================================================================
# Prefer the file written by the .Rmd (cor_between_individual.csv, whichever of
# brms / MCMCglmm you ran); fall back to the shipped mcmcglmm_cor.csv.
cor_file <- here::here("output", "cor_between_individual.csv")
if (!file.exists(cor_file)) stop("cor_between_individual.csv not found")
cor_df <- read_csv(cor_file)

# harmonise column names (brms export uses LCI/UCI; some files use LCL/UCL)
if (!"LCI" %in% names(cor_df)) cor_df <- rename(cor_df, LCI = LCL, UCI = UCL)
if (!"r" %in% names(cor_df) && "Estimate" %in% names(cor_df)) cor_df <- rename(cor_df, r = Estimate)

# split the Group column (Global, North_Bib, North_NoBib, South_Bib, South_NoBib)
# into a region (row) and a type (Bibbed / Non-Bibbed / Global)
cor_df <- cor_df %>%
  mutate(
    region = case_when(
      str_detect(Group, "^North") ~ "Northern",
      str_detect(Group, "^South") ~ "Southern",
      TRUE ~ "Global"
    ),
    type = case_when(
      str_detect(Group, "NoBib") ~ "Non-Bibbed",
      str_detect(Group, "_Bib")  ~ "Bibbed",
      TRUE ~ "Global"
    ),
    region = factor(region, levels = c("Southern", "Northern", "Global")),
    type   = factor(type,   levels = c("Bibbed", "Non-Bibbed", "Global"))
  ) %>%
  # small vertical offset so Bibbed/Non-Bibbed don't overlap within a region row
  mutate(y_num = as.numeric(region) + case_when(
    type == "Bibbed"     ~  0.12,
    type == "Non-Bibbed" ~ -0.12,
    TRUE                 ~  0
  )) %>%
  # clean floating-point noise (e.g. -1.11e-16) so the x-axis labels don't
  # render in scientific notation
  mutate(across(c(r, LCI, UCI), ~ ifelse(abs(.x) < 1e-8, 0, .x)))

fig5 <- ggplot(cor_df, aes(x = r, y = y_num)) +
  geom_vline(xintercept = 0, linetype = "dotted", colour = "grey30") +
  geom_errorbarh(aes(xmin = LCI, xmax = UCI, colour = type),
                 height = 0, linewidth = LINE_SIZE) +
  geom_point(aes(colour = type, shape = type), size = POINT_SIZE + 1) +
  scale_y_continuous(breaks = 1:3, labels = levels(cor_df$region),
                     limits = c(0.5, 3.5), expand = c(0, 0)) +
  scale_x_continuous(limits = c(-0.9, 0.3), breaks = seq(-0.9, 0.3, 0.3),
                     labels = scales::label_number(accuracy = 0.1)) +
  scale_colour_manual(values = c(Bibbed = GREY_DARK, `Non-Bibbed` = GREY_LIGHT, Global = COL_CONTR),
                      name = NULL) +
  scale_shape_manual(values = c(Bibbed = 16, `Non-Bibbed` = 17, Global = 15),
                     name = NULL) +
  labs(x = "Correlation Coefficient", y = NULL) +
  theme(legend.position = "bottom")

fig5

ggsave(file.path(FIG_DIR, "fig5_correlation.png"), fig5,
       width = 7, height = 4.2, dpi = FIG_DPI)

# =============================================================================
#  FIG 7 — Contest success of bibbed males (N vs R trials, by population)
# =============================================================================
wins <- rd("wins_obs.csv") %>%
  mutate(
    Trial = recode(wot_type, N = "Unmanipulated", R = "Colour-reversed"),
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(wot_pop, levels = c("North", "South")),
    BibStatus = factor(ifelse(wot_Bibbed == 1, "Bibbed", "Non-Bibbed"),
                       levels = c("Bibbed", "Non-Bibbed")),
    # errorbar bounds clamped to [0, 1] since these are probabilities
    ymin = pmax(0, mean - se),
    ymax = pmin(1, mean + se)
  )

panel_labels7 <- make_panel_labels("Trial", c("Unmanipulated", "Colour-reversed"))

# p-values from the contest-success GLMM (wot_winner ~ wot_Bibbed * wot_type * wot_pop):
#   Unmanip. North p=0.1188 (N.S.) | Unmanip. South p=0.0074 (P<0.05)
#   Reversed North p=0.0895 (N.S.) | Reversed South p=0.0222 (P<0.05)
sig_df7 <- make_sig_df("Trial", c("Unmanipulated", "Colour-reversed"),
                       annotations = c("N.S", "P < 0.05", "N.S", "P < 0.05"))

fig7 <- build_dodge_pointrange_fig(
  df = wins, y_var = "mean", ymin_var = "ymin", ymax_var = "ymax",
  y_lab = "GLMM estimated mean contest success",
  panel_labels = panel_labels7, sig_df = sig_df7
)
fig7

ggsave(file.path(FIG_DIR, "fig7_wins.png"), fig7,
       width = 9, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 8 — Contest aggression by bib morph, population and trial type (Table VI)
# =============================================================================
emm <- rd("aggression_contest_emm.csv") %>%
  mutate(
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(Population, levels = c("North", "South")),
    # re-level to "Non-Bibbed" (capital B) so this matches Fig 7's BibStatus
    # spelling and both figures can share BIB_COLS / BIB_SHAPES
    BibStatus = factor(recode(Morph, `Non-bibbed` = "Non-Bibbed"),
                       levels = c("Bibbed", "Non-Bibbed"))
  )

panel_labels8 <- make_panel_labels("Trial", c("Unmanipulated", "Colour-reversed"))

# p-values from the contest-aggression GLMM (wot_aggressive ~ wot_Bibbed * wot_type * wot_pop):
#   Unmanip. North p=0.1157 (N.S.) | Unmanip. South p=0.0241 (P<0.05)
#   Reversed North p=0.3886 (N.S.) | Reversed South p=0.0035 (P<0.05)
# NOTE: this model returned a singular fit (RivalID variance = 0) — worth
# confirming with a co-author / supervisor before treating these p-values
# as final for publication.
sig_df8 <- make_sig_df("Trial", c("Unmanipulated", "Colour-reversed"),
                       annotations = c("N.S", "P < 0.05", "N.S", "P < 0.05"))

fig8 <- build_dodge_pointrange_fig(
  df = emm, y_var = "prob", ymin_var = "asymp.LCL", ymax_var = "asymp.UCL",
  y_lab = "Estimated proportion aggressive",
  panel_labels = panel_labels8, sig_df = sig_df8
)
fig8

ggsave(file.path(FIG_DIR, "fig8_aggression.png"), fig8,
       width = 11, height = 4.6, dpi = FIG_DPI)

message("All figures written to ", FIG_DIR)
