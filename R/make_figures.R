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

fig2 <- f2a + f2b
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

fig3 <- f3a + f3b
ggsave(file.path(FIG_DIR, "fig3_boldness.png"), fig3,
       width = 11, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 4 — Repeatability (ICC, link scale): by population and by bib
# =============================================================================
icc <- rd("icc_reproduced.csv") %>%
  mutate(facet = recode(facet, Population = "By population", Bib = "By bib"),
         facet = factor(facet, levels = c("By population", "By bib")),
         label = paste(Trait, Group),
         label = fct_rev(factor(label, levels = unique(label))))

fig4 <- ggplot(icc, aes(ICC, label, colour = Trait)) +
  geom_vline(xintercept = 0, linetype = "dashed") +
  geom_errorbarh(aes(xmin = LCL, xmax = UCL), height = 0, linewidth = LINE_SIZE) +
  geom_point(size = POINT_SIZE + 0.6) +
  scale_colour_manual(values = c(Aggression = COL_NORTH, Boldness = COL_SOUTH),
                      name = NULL) +
  facet_wrap(~facet, scales = "free_y") +
  labs(x = "Repeatability (ICC, link scale)", y = NULL) +
  theme(legend.position = c(0.93, 0.12), legend.justification = c(1, 0))
ggsave(file.path(FIG_DIR, "fig4_repeatability.png"), fig4,
       width = 11, height = 5, dpi = FIG_DPI)

# =============================================================================
#  FIG 5 — Behavioural syndrome: between-individual aggression <-> boldness
#  Score coding (0 = bold): negative correlation => aggressive males BOLDER.
# =============================================================================
cor_df <- rd("mcmcglmm_cor.csv") %>%
  mutate(label = recode(Group,
                        Global = "Global", North_Bib = "North \u00b7 Bib",
                        North_NoBib = "North \u00b7 Non-bib",
                        South_Bib = "South \u00b7 Bib",
                        South_NoBib = "South \u00b7 Non-bib"),
         label = fct_rev(factor(label, levels = c(
           "Global", "North \u00b7 Bib", "North \u00b7 Non-bib",
           "South \u00b7 Bib", "South \u00b7 Non-bib"))))

# manuscript brms global reference: -0.15 [-0.22, -0.07]
ms_ref <- tibble(label = factor("Global", levels = levels(cor_df$label)),
                 r = -0.15, LCI = -0.22, UCI = -0.07,
                 source = "Manuscript brms (global)")
cor_df$source <- "MCMCglmm (this re-analysis)"

fig5 <- ggplot(cor_df, aes(r, label)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40") +
  geom_errorbarh(aes(xmin = LCI, xmax = UCI, colour = source), height = 0,
                 linewidth = LINE_SIZE) +
  geom_point(aes(colour = source, shape = source), size = POINT_SIZE + 1) +
  geom_errorbarh(data = ms_ref, aes(xmin = LCI, xmax = UCI, colour = source),
                 height = 0.12, position = position_nudge(y = 0.28)) +
  geom_point(data = ms_ref, aes(colour = source, shape = source), size = 3,
             position = position_nudge(y = 0.28)) +
  scale_colour_manual(values = c("MCMCglmm (this re-analysis)" = COL_MCMC,
                                 "Manuscript brms (global)"    = COL_MS),
                      name = NULL) +
  scale_shape_manual(values = c("MCMCglmm (this re-analysis)" = 16,
                                "Manuscript brms (global)"    = 15),
                     name = NULL) +
  labs(x = "Between-individual correlation (aggression vs boldness)", y = NULL,
       title = "Behavioural syndrome: aggressive males are bolder") +
  theme(legend.position = "bottom")
ggsave(file.path(FIG_DIR, "fig5_correlation.png"), fig5,
       width = 8, height = 5.2, dpi = FIG_DPI)

# =============================================================================
#  FIG 7 — Contest success of bibbed males (N vs R trials, by population)
# =============================================================================
wins <- rd("wins_obs.csv") %>%
  filter(wot_Bibbed == 1) %>%
  mutate(Trial = recode(wot_type, N = "Unmanipulated", R = "Colour-reversed"),
         Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
         Population = wot_pop)

fig7 <- ggplot(wins, aes(Population, mean, fill = Population)) +
  geom_col(width = 0.65) +
  geom_errorbar(aes(ymin = pmax(0, mean - se), ymax = pmin(1, mean + se)),
                width = 0.15) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_text(aes(label = sprintf("%.2f", mean), y = pmin(1, mean + se) + 0.04),
            size = 3.3) +
  scale_fill_manual(values = POP_COLS) +
  facet_wrap(~Trial) +
  coord_cartesian(ylim = c(0, 1)) +
  labs(x = NULL, y = "P(bibbed male wins)",
       title = "Contest success of bibbed males")
ggsave(file.path(FIG_DIR, "fig7_wins.png"), fig7,
       width = 9, height = 4.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 8 — Contest aggression by bib morph, population and trial type (Table VI)
# =============================================================================
emm <- rd("aggression_contest_emm.csv") %>%
  mutate(Trial = factor(Trial, levels = c("Unmanipulated", "Colour-reversed")),
         grp   = paste(Population, Morph),
         grp   = fct_rev(factor(grp, levels = c(
           "North Bibbed", "North Non-bibbed",
           "South Bibbed", "South Non-bibbed"))),
         filled = Morph == "Bibbed")

fig8 <- ggplot(emm, aes(prob, grp, colour = Population)) +
  geom_vline(xintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_errorbarh(aes(xmin = asymp.LCL, xmax = asymp.UCL), height = 0,
                 linewidth = LINE_SIZE) +
  geom_point(aes(shape = filled, fill = Population), size = POINT_SIZE + 1) +
  scale_colour_manual(values = POP_COLS) +
  scale_fill_manual(values = POP_COLS) +
  scale_shape_manual(values = c(`TRUE` = 21, `FALSE` = 21)) +  # filled vs open below
  facet_wrap(~Trial) +
  coord_cartesian(xlim = c(0, 1)) +
  labs(x = "Estimated proportion aggressive", y = NULL,
       title = "Contest aggression by bib morph, population and trial type")
# open circles for non-bibbed: overplot white-filled points
fig8 <- fig8 +
  geom_point(data = subset(emm, !filled), aes(prob, grp),
             shape = 21, fill = "white", size = POINT_SIZE - 0.2,
             inherit.aes = FALSE,
             colour = subset(emm, !filled) %>%
               mutate(c = POP_COLS[Population]) %>% pull(c))
ggsave(file.path(FIG_DIR, "fig8_aggression.png"), fig8,
       width = 11, height = 4.6, dpi = FIG_DPI)

message("All figures written to ", FIG_DIR)
