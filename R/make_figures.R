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

# Helper: significance brackets drawn from a small data frame (one row per bracket;
# columns Trial, xmin, xmax, y_position, annotation). Plain segments/text are used
# because ggsignif's manual mode merges brackets that share the same label.
sig_brackets <- function(df, tip = 0.02) list(
  geom_segment(data = df, aes(x = xmin, xend = xmax, y = y_position, yend = y_position),
               inherit.aes = FALSE, colour = "black"),
  geom_segment(data = df, aes(x = xmin, xend = xmin, y = y_position, yend = y_position - tip),
               inherit.aes = FALSE, colour = "black"),
  geom_segment(data = df, aes(x = xmax, xend = xmax, y = y_position, yend = y_position - tip),
               inherit.aes = FALSE, colour = "black"),
  geom_text(data = df, aes(x = (xmin + xmax) / 2, y = y_position + 0.04, label = annotation),
            inherit.aes = FALSE, size = 3.3))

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

global_bold <- mean(agg_ind$mean_agg, na.rm = TRUE)

f2b <- ggplot(agg_rank, aes(x, mean_agg, colour = Population)) +
  geom_point(size = POINT_SIZE) +
  geom_hline(yintercept = global_bold, linetype = "dashed", colour = "black") +
  scale_colour_manual(values = POP_COLS, name = NULL) +
  labs(x = "Individual (ranked)", y = "Mean aggression probability",
       title = "Individual aggression scores", tag = "b") +
  theme(legend.position = c(0.02, 0.98), legend.justification = c(0, 1))

fig2 <- f2a/f2b
fig2

ggsave(file.path(FIG_DIR, "fig2_aggression.png"), fig2,
       width = 6, height = 6, dpi = FIG_DPI)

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
       width = 6, height = 6, dpi = FIG_DPI)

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
#  FIG 5 — Aggression <-> bold/shy score correlations from the bivariate models
#  (a) within-individual (residual) and (b) between-individual (ID-level).
#  Score coding (0 = bold, 3 = shy): negative correlation => aggression goes with
#  BOLDER responses. Southern non-bibbed males are absent: they never showed
#  aggression on a scored presentation, so no correlation can be estimated.
# =============================================================================
cor_df <- rd("cor_within_between.csv") %>%
  mutate(
    region = case_when(str_detect(Group, "^North") ~ "Northern",
                       str_detect(Group, "^South") ~ "Southern",
                       TRUE ~ "Global"),
    type   = case_when(str_detect(Group, "NoBib") ~ "Non-Bibbed",
                       str_detect(Group, "_Bib")  ~ "Bibbed",
                       TRUE ~ "Global"),
    region = factor(region, levels = c("Southern", "Northern", "Global")),
    type   = factor(type,   levels = c("Bibbed", "Non-Bibbed", "Global")),
    level  = factor(level, levels = c("Within-individual (residual)", "Between-individual")),
    # small vertical offset so Bibbed/Non-Bibbed don't overlap within a region row
    y_num  = as.numeric(region) + case_when(type == "Bibbed" ~ 0.12,
                                            type == "Non-Bibbed" ~ -0.12,
                                            TRUE ~ 0))

fig5_panel <- function(lev, tag) {
  ggplot(filter(cor_df, level == lev), aes(x = r, y = y_num)) +
    geom_vline(xintercept = 0, linetype = "dotted", colour = "grey30") +
    geom_errorbarh(aes(xmin = LCI, xmax = UCI, colour = type),
                   height = 0, linewidth = LINE_SIZE) +
    geom_point(aes(colour = type, shape = type), size = POINT_SIZE + 1) +
    scale_y_continuous(breaks = 1:3, labels = levels(cor_df$region),
                       limits = c(0.5, 3.5), expand = c(0, 0)) +
    scale_x_continuous(limits = c(-1, 1), breaks = seq(-1, 1, 0.5),
                       labels = scales::label_number(accuracy = 0.1)) +
    scale_colour_manual(values = c(Bibbed = "grey40", `Non-Bibbed` = "grey70", Global = "black"),
                        name = NULL, drop = FALSE) +
    scale_shape_manual(values = c(Bibbed = 16, `Non-Bibbed` = 17, Global = 15),
                       name = NULL, drop = FALSE) +
    labs(x = "Correlation coefficient", y = NULL, title = lev, tag = tag) +
    theme_classic(base_size = 14) +
    theme(legend.position = "bottom", plot.title = element_text(size = 13),
          plot.tag = element_text(face = "bold"))
}

fig5 <- fig5_panel("Within-individual (residual)", "A") /
  fig5_panel("Between-individual", "B") +
  plot_layout(guides = "collect") & theme(legend.position = "bottom")
fig5

ggsave(file.path(FIG_DIR, "fig5_correlation.png"), fig5,
       width = 7, height = 7.5, dpi = FIG_DPI)

# =============================================================================
#  FIG 7 — Contest success of bibbed males (N vs R trials, by population)
# =============================================================================
# GLMM-estimated win probabilities (back-transformed, 95% CI) written by the .Rmd.
# Population = each male's own population.
wins <- rd("wins_contest_emm.csv") %>%
  mutate(
    Trial = recode(wot_type, N = "Unmanipulated", R = "Colour-reversed"),
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(pop, levels = c("North", "South")),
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
  y_position = c(1.02, 1.02, 1.02, 1.02),
  # Bib vs non-bib contrasts from Table V (edit if the model output changes)
  annotation = c("P < 0.05", "P < 0.05", "N.S", "N.S")
)

fig7 <- ggplot(wins, aes(x = Population, y = prob, colour = BibStatus, shape = BibStatus)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_pointrange(
    aes(ymin = asymp.LCL, ymax = asymp.UCL),
    position = position_dodge(width = 0.4),
    linewidth = LINE_SIZE, size = POINT_SIZE * 0.6, fatten = 3
  ) +
  sig_brackets(sig_df) +
  geom_text(data = panel_labels, aes(x = -Inf, y = Inf, label = label),
            inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, size = 6) +
  scale_colour_manual(values = c(Bibbed = "black", `Non-Bibbed` = "grey55"), name = NULL) +
  scale_shape_manual(values = c(Bibbed = 18, `Non-Bibbed` = 16), name = NULL) +
  scale_y_continuous(limits = c(0, 1.1), breaks = seq(0, 1, 0.25)) +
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
       width = 7, height = 7, dpi = FIG_DPI)

# =============================================================================
#  FIG 8 — Contest aggression by bib morph, population and trial type (Table VI)
# =============================================================================
emm <- rd("aggression_contest_emm.csv") %>%
  mutate(
    Trial = recode(wot_type, N = "Unmanipulated", R = "Colour-reversed"),
    Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
    Population = factor(pop, levels = c("North", "South")),
    BibStatus = factor(ifelse(wot_Bibbed == 1, "Bibbed", "Non-bibbed"),
                       levels = c("Bibbed", "Non-bibbed")))

panel_labels8 <- tibble(
  Trial = factor(c("Unmanipulated", "Colour-reversed"), levels = levels(emm$Trial)),
  label = c("A", "B"))

sig_df8 <- tibble(
  Trial = factor(c("Unmanipulated", "Unmanipulated", "Colour-reversed", "Colour-reversed"),
                 levels = levels(emm$Trial)),
  Population = c("North", "South", "North", "South"),
  xmin = c(1 - 0.1, 2 - 0.1, 1 - 0.1, 2 - 0.1),
  xmax = c(1 + 0.1, 2 + 0.1, 1 + 0.1, 2 + 0.1),
  y_position = c(1.02, 1.02, 1.02, 1.02),
  # Bib vs non-bib contrasts from Table VI (edit if the model output changes)
  annotation = c("P < 0.05", "N.S", "N.S", "P < 0.05")
)

fig8 <- ggplot(emm, aes(x = Population, y = prob, colour = BibStatus, shape = BibStatus)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_pointrange(
    aes(ymin = asymp.LCL, ymax = asymp.UCL),
    position = position_dodge(width = 0.4),
    linewidth = LINE_SIZE, size = POINT_SIZE * 0.6, fatten = 3
  ) +
  sig_brackets(sig_df8) +
  geom_text(data = panel_labels8, aes(x = -Inf, y = Inf, label = label),
            inherit.aes = FALSE, hjust = -0.4, vjust = 1.4, size = 6) +
  scale_colour_manual(values = c(Bibbed = "black", `Non-bibbed` = "grey55"), name = NULL) +
  scale_shape_manual(values = c(Bibbed = 18, `Non-bibbed` = 16), name = NULL) +
  scale_y_continuous(limits = c(0, 1.1), breaks = seq(0, 1, 0.25)) +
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
       width = 7, height = 7, dpi = FIG_DPI)

message("All figures written to ", FIG_DIR)