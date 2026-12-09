# =============================================================================
#  make_figures.R
#  Ctenophorus pictus behaviour study: figures for the analysis.
#
#  Run AFTER knitting R/Pictus_behaviour_models_BAYES.Rmd, which writes the
#  output/*.csv files this script reads. Open the project via the .Rproj, then
#      source("R/make_figures.R")
#  Figures are written to figures/ as 300-dpi PNGs.
#
#  Fig 2  Antipredator aggression and boldness by population and bib morph
#  Fig 3  Repeatability and between-individual correlation
#  Fig 4  Contest outcomes, the bibbed male's advantage, and arena temperature
#  Fig 5  Time to contest resolution
# =============================================================================
library(here)
library(tidyverse)
library(patchwork)

# ---- SETTINGS ---------------------------------------------------------------
COL_NORTH <- "#B5532A"; COL_SOUTH <- "#2F6C8E"
POP_COLS  <- c(North = COL_NORTH, South = COL_SOUTH)
OUT_COLS  <- c("Bibbed male won" = "grey15", "No-contest" = "grey80", "Non-bibbed male won" = "grey50")
TRIAL_COLS <- c("Unmanipulated" = "grey15", "Colour-reversed" = "#C77B1E")
FIG_DPI <- 300
TRIAL_LABS <- c("Unmanipulated" = "Unmanipulated", "Colour-reversed" = "Colour-\nreversed")

theme_set(theme_classic(base_size = 11) +
            theme(plot.tag = element_text(face = "bold", size = 12), strip.background = element_blank(),
                  strip.text = element_text(size = 11, hjust = 0), legend.position = "bottom",
                  legend.title = element_blank(), axis.text = element_text(colour = "black")))

FIG_DIR <- here::here("figures"); OUT_DIR <- here::here("output")
dir.create(FIG_DIR, showWarnings = FALSE)
rd <- function(f) readr::read_csv(file.path(OUT_DIR, f), show_col_types = FALSE)

# =============================================================================
#  FIG 2. Antipredator behaviour: each male's raw mean (small points) and the
#  model's population-average estimate (open circle: posterior median; bar:
#  95% credible interval), centred on each group.
# =============================================================================
grp_levels <- c("North, non-bibbed", "North, bibbed", "South, non-bibbed", "South, bibbed")
grp_labels <- c("North\nnon-bibbed", "North\nbibbed", "South\nnon-bibbed", "South\nbibbed")
ind <- rd("behaviour_individual_means.csv") %>%
  mutate(group = factor(paste0(Population, ", ", tolower(Morph)), levels = grp_levels, labels = grp_labels))
est <- rd("behaviour_group_estimates.csv") %>%
  mutate(Population = word(quantity, 1, sep = ","),
         group = factor(quantity, levels = grp_levels, labels = grp_labels))

beh_panel <- function(trait_name, yvar, ylab, tag, ylim) {
  ggplot(ind, aes(group, .data[[yvar]], colour = Population)) +
    geom_point(position = position_jitter(width = 0.2, height = 0, seed = 2), size = 1.5, alpha = 0.4) +
    # model estimate centred on its group, drawn over the raw points
    geom_pointrange(data = filter(est, trait == trait_name),
                    aes(y = estimate, ymin = lower, ymax = upper),
                    shape = 21, fill = "white", stroke = 1.2, size = 0.75, linewidth = 1.1) +
    scale_colour_manual(values = POP_COLS, guide = "none") +
    coord_cartesian(ylim = ylim) +
    labs(x = NULL, y = ylab, tag = tag)
}
fig2 <- beh_panel("Aggression probability", "mean_agg", "Probability of aggression\nper presentation", "A", c(0, 0.33)) /
  beh_panel("Expected bold/shy score", "mean_score", "Bold/shy score\n(0 = boldest, 3 = shyest)", "B", c(0, 3))
ggsave(file.path(FIG_DIR, "fig2_antipredator.png"), fig2, width = 5.2, height = 6.2, dpi = FIG_DPI)

# =============================================================================
#  FIG 3. Individual consistency: repeatability of each trait and the
#  between-individual correlation between them (posterior median, 95% CrI).
# =============================================================================
rc <- rd("repeatability_and_correlation.csv") %>%
  filter(!str_detect(quantity, " - ")) %>%
  mutate(quantity = factor(quantity, levels = rev(c("All males", "Northern", "Southern", "Bibbed", "Non-bibbed"))),
         measure  = factor(measure, levels = c("Repeatability: aggression", "Repeatability: bold/shy score",
                                               "Between-individual correlation"),
                           labels = c("Repeatability:\naggression", "Repeatability:\nbold/shy score",
                                      "Between-individual\ncorrelation")),
         all = quantity == "All males")
fig3_panel <- function(m, tag, xlim, xlab, vline, show_y) {
  ggplot(filter(rc, measure == m), aes(estimate, quantity, shape = all)) +
    geom_vline(xintercept = vline, linetype = "dotted", colour = "grey40") +
    geom_pointrange(aes(xmin = lower, xmax = upper), linewidth = 0.8, size = 0.6) +
    scale_shape_manual(values = c(`TRUE` = 15, `FALSE` = 16), guide = "none") +
    coord_cartesian(xlim = xlim) +
    labs(x = xlab, y = NULL, title = m, tag = tag) +
    theme(plot.title = element_text(size = 10.5),
          axis.text.y = if (show_y) element_text() else element_blank(),
          axis.ticks.y = if (show_y) element_line() else element_blank())
}
ms <- levels(rc$measure)
fig3 <- fig3_panel(ms[1], "A", c(0, 0.6), "Repeatability", 0, TRUE) +
  fig3_panel(ms[2], "B", c(0, 0.6), "Repeatability", 0, FALSE) +
  fig3_panel(ms[3], "C", c(-1, 1), "Correlation", 0, FALSE)
ggsave(file.path(FIG_DIR, "fig3_consistency.png"), fig3, width = 7.5, height = 3.2, dpi = FIG_DPI)

# =============================================================================
#  FIG 4. Contest outcomes. A: every contest by outcome. B: probability that
#  the bibbed male wins a decisive contest. C: where his advantage comes from,
#  with and without adjusting for arena temperature. D: probability that the
#  bibbed male wins against arena temperature.
# =============================================================================
con <- rd("contests_one_row.csv") %>%
  mutate(trial = factor(trial, levels = c("Unmanipulated", "Colour-reversed")),
         outcome = factor(outcome, levels = c("Bibbed male won", "No-contest", "Non-bibbed male won")))
cnt <- count(con, trial, outcome)
f4a <- ggplot(cnt, aes(trial, n, fill = outcome)) +
  geom_col(width = 0.6, colour = "white") +
  geom_text(aes(label = n, colour = outcome), position = position_stack(vjust = 0.5), size = 3.6, show.legend = FALSE) +
  scale_fill_manual(values = OUT_COLS) +
  scale_colour_manual(values = c("Bibbed male won" = "white", "No-contest" = "black", "Non-bibbed male won" = "white")) +
  scale_x_discrete(labels = TRIAL_LABS) +
  labs(x = NULL, y = "Number of contests", tag = "A") +
  guides(fill = guide_legend(nrow = 3)) + theme(legend.position = "bottom", legend.key.size = unit(0.35, "cm"))

win <- rd("contest_win_estimates.csv") %>% filter(model == "Main model")
raw <- con %>% filter(decisive) %>% group_by(trial) %>% summarise(prop = mean(bib_won), lab = paste0(sum(bib_won), "/", n()))
pw  <- win %>% filter(str_detect(quantity, "^P\\(")) %>%
  mutate(trial = factor(c("Unmanipulated", "Colour-reversed"), levels = levels(con$trial)))
f4b <- ggplot(pw, aes(trial, estimate)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_pointrange(aes(ymin = lower, ymax = upper), linewidth = 0.9, size = 0.7) +
  geom_point(data = raw, aes(y = prop), shape = 4, size = 2.6, position = position_nudge(x = 0.18)) +
  geom_text(data = raw, aes(y = prop, label = lab), size = 3.2, hjust = 0, position = position_nudge(x = 0.24)) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
  scale_x_discrete(labels = TRIAL_LABS) +
  labs(x = NULL, y = "Probability the bibbed male wins\n(decisive contests)", tag = "B")

# C: the two components of the bibbed males' advantage, without and with arena temperature
comp_q <- c("Intrinsic advantage of bibbed males (log-odds)", "Advantage from displaying a bib (log-odds)")
dc <- rd("contest_win_estimates.csv") %>%
  filter(model %in% c("Main model", "Adjusted for temperature"), quantity %in% comp_q) %>%
  mutate(lab = factor(ifelse(quantity == comp_q[1], "Intrinsic to\nthe male", "From displaying\na bib"),
                      levels = c("From displaying\na bib", "Intrinsic to\nthe male")),
         model = factor(ifelse(model == "Main model", "Trial type only", "Adjusted for temperature"),
                        levels = c("Trial type only", "Adjusted for temperature")))
pd <- position_dodge(width = 0.55)
f4c <- ggplot(dc, aes(estimate, lab, shape = model, colour = model, group = model)) +
  geom_vline(xintercept = 0, linetype = "dotted", colour = "grey40") +
  geom_pointrange(aes(xmin = lower, xmax = upper), linewidth = 0.8, size = 0.6, position = pd) +
  geom_text(aes(x = upper, label = sprintf("  %.0f%%", 100 * pr_above)), hjust = 0, size = 3,
            position = pd, show.legend = FALSE) +
  scale_shape_manual(values = c(16, 1)) +
  scale_colour_manual(values = c("grey15", "#C77B1E")) +
  scale_x_continuous(limits = c(-1, 2.6)) +
  labs(x = "Advantage of bibbed males (log-odds)", y = NULL, tag = "C") +
  guides(shape = guide_legend(nrow = 2), colour = guide_legend(nrow = 2))

# D: probability that the bibbed male wins against arena temperature. Curves and bands are
# the posterior median and 95% credible interval for a typical pair (temperature model);
# points are contests (1 = bibbed male won), jittered vertically.
curve <- rd("contest_temperature_curve.csv") %>%
  mutate(trial = factor(trial, levels = c("Unmanipulated", "Colour-reversed")))
dec4 <- filter(con, decisive)
f4d <- ggplot(curve, aes(temp, estimate, colour = trial, fill = trial)) +
  geom_hline(yintercept = 0.5, linetype = "dotted", colour = "grey40") +
  geom_ribbon(aes(ymin = lower, ymax = upper), alpha = 0.15, colour = NA) +
  geom_line(linewidth = 1) +
  geom_point(data = dec4, aes(x = temp, y = bib_won), inherit.aes = FALSE,
             position = position_jitter(width = 0, height = 0.035, seed = 3),
             shape = 21, size = 1.9, stroke = 0.7,
             colour = TRIAL_COLS[as.character(dec4$trial)], fill = "white") +
  scale_colour_manual(values = TRIAL_COLS) + scale_fill_manual(values = TRIAL_COLS) +
  scale_y_continuous(limits = c(-0.05, 1.05), breaks = seq(0, 1, 0.25)) +
  labs(x = "Arena temperature (\u00b0C)", y = "Probability the bibbed male wins", tag = "D") +
  guides(colour = guide_legend(nrow = 2), fill = guide_legend(nrow = 2))

fig4 <- (f4a + f4b) / (f4c + f4d) + plot_layout(heights = c(1, 1))
ggsave(file.path(FIG_DIR, "fig4_contests.png"), fig4, width = 8.4, height = 7.6, dpi = FIG_DPI)

# =============================================================================
#  FIG 5. Time to resolution: cumulative probability that a contest has been
#  won by the bibbed male (A) or the non-bibbed male (B). No-contests are
#  censored (ticks). Curves are nonparametric (Aalen-Johansen) estimates.
# =============================================================================
cif <- function(d) {                       # cumulative incidence with competing outcomes
  times <- sort(unique(d$duration)); S <- 1; c1 <- 0; c2 <- 0; out <- list(tibble(t = 0, bib = 0, non = 0))
  for (t in times) {
    at_risk <- sum(d$duration >= t)
    d1 <- sum(d$duration == t & d$outcome == "Bibbed male won")
    d2 <- sum(d$duration == t & d$outcome == "Non-bibbed male won")
    c1 <- c1 + S * d1 / at_risk; c2 <- c2 + S * d2 / at_risk; S <- S * (1 - (d1 + d2) / at_risk)
    out[[length(out) + 1]] <- tibble(t = t, bib = c1, non = c2)
  }
  bind_rows(out)
}
curves <- con %>% group_by(trial) %>% group_modify(~ cif(.x)) %>% ungroup() %>%
  pivot_longer(c(bib, non), names_to = "who", values_to = "p") %>%
  mutate(who = recode(who, bib = "Won by the bibbed male", non = "Won by the non-bibbed male"))
cens <- con %>% filter(!decisive) %>% select(trial, duration) %>%
  crossing(who = unique(curves$who)) %>%
  left_join(curves, by = c("trial", "who"), relationship = "many-to-many") %>%
  filter(t <= duration) %>% group_by(trial, who, duration) %>% slice_max(t, n = 1) %>% ungroup()
fig5 <- ggplot(curves, aes(t, p, colour = trial)) +
  geom_step(linewidth = 0.9) +
  geom_point(data = cens, aes(x = duration, y = p), shape = 3, size = 2, stroke = 0.9) +
  facet_wrap(~ who) +
  scale_colour_manual(values = TRIAL_COLS) +
  scale_y_continuous(limits = c(0, 1), breaks = seq(0, 1, 0.25)) +
  scale_x_continuous(limits = c(0, 30), breaks = seq(0, 30, 5)) +
  labs(x = "Time since start of contest (min)", y = "Cumulative probability")
ggsave(file.path(FIG_DIR, "fig5_time_to_resolution.png"), fig5, width = 7.2, height = 3.6, dpi = FIG_DPI)

message("All figures written to ", FIG_DIR)

## Some lizard have mastered remote work: one rock, zero meetings.