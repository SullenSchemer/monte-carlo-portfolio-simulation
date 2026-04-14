# Visualize portfolio return distributions and asset proportions
#
# Produces publication-ready plots:
# 1. Histogram of cumulative returns with normal curve overlay
# 2. Dual-axis plot: asset proportions (lines) vs cumulative return (points)

library(tidyverse)
library(scales)
library(glue)

plot_return_histogram <- function(
    simulation_results,
    output_path = NULL) {

  # Compute statistics for subtitle
  mean_return <- mean(simulation_results$cum_return)
  se_return <- sd(simulation_results$cum_return) / sqrt(nrow(simulation_results))
  ci_lower <- mean_return - 1.96 * se_return
  ci_upper <- mean_return + 1.96 * se_return

  # Dynamic subtitle with formatted percentages
  subtitle_text <- glue(
    "Mean = {round(mean_return * 100, 1)}%, 95% CI = [{round(ci_lower * 100, 1)}%, {round(ci_upper * 100, 1)}%]"
  )

  # Main plot
  p <- ggplot(simulation_results, aes(x = cum_return)) +
    # Histogram: density-scaled so bars integrate to 1
    geom_histogram(
      aes(y = after_stat(density)),
      bins = 50,
      fill = "steelblue",
      color = "white",
      alpha = 0.7
    ) +
    # Mean line
    geom_vline(
      xintercept = mean_return,
      color = "red",
      linetype = "dashed",
      linewidth = 1,
      name = "Mean"
    ) +
    # Confidence interval boundaries
    geom_vline(
      xintercept = c(ci_lower, ci_upper),
      color = "red",
      linetype = "dotted",
      linewidth = 0.8
    ) +
    # Normal distribution overlay
    stat_function(
      fun = dnorm,
      args = list(
        mean = mean(simulation_results$cum_return),
        sd = sd(simulation_results$cum_return)
      ),
      color = "darkred",
      linewidth = 1.2,
      alpha = 0.8
    ) +
    # Formatting
    scale_x_continuous(
      labels = percent_format(),
      limits = c(NA, NA)
    ) +
    scale_y_continuous(expand = c(0, 0)) +
    labs(
      title = "Distribution of Total Portfolio Returns Across 1000 Simulations",
      subtitle = subtitle_text,
      x = "Total Portfolio Return",
      y = "Density"
    ) +
    theme_minimal() +
    theme(
      plot.title = element_text(size = 14, face = "bold"),
      plot.subtitle = element_text(size = 11),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(color = "gray90")
    )

  if (!is.null(output_path)) {
    ggsave(output_path, p, width = 8, height = 5, dpi = 300)
    cat("Histogram saved to:", output_path, "\n")
  }

  p
}


plot_proportions_and_return <- function(
    portfolio_df,
    output_path = NULL) {

  # Scaling factor to align two axes
  max_prop <- max(
    portfolio_df$prop_A,
    portfolio_df$prop_B,
    portfolio_df$prop_C
  )
  max_cum_return <- max(portfolio_df$cum_return)
  scale_factor <- max_cum_return / max_prop

  # Plot with dual axes
  p <- ggplot(portfolio_df, aes(x = day)) +
    # Asset proportion lines
    geom_line(aes(y = prop_A, color = "A"), linewidth = 1) +
    geom_line(aes(y = prop_B, color = "B"), linewidth = 1) +
    geom_line(aes(y = prop_C, color = "C"), linewidth = 1) +
    # Cumulative return as scaled points
    geom_point(
      aes(y = cum_return / scale_factor),
      size = 1.5,
      color = "black",
      shape = 15
    ) +
    # Primary y-axis: proportions
    scale_y_continuous(
      name = "Asset Proportions",
      limits = c(0, 0.45),
      sec.axis = sec_axis(
        trans = ~ . * scale_factor,
        name = "Cumulative Portfolio Return",
        labels = percent_format()
      )
    ) +
    # Colors: Set2 palette (color-blind friendly)
    scale_color_manual(
      name = "Asset",
      values = c("A" = "#66C2A5", "B" = "#FC8D62", "C" = "#8DA0CB")
    ) +
    labs(
      title = "Portfolio Proportions and Cumulative Return Over Time",
      x = "Trading Day"
    ) +
    theme_minimal() +
    theme(
      legend.position = "top",
      legend.direction = "horizontal",
      plot.title = element_text(size = 14, face = "bold"),
      panel.grid.minor = element_blank()
    )

  if (!is.null(output_path)) {
    ggsave(output_path, p, width = 8, height = 5, dpi = 300)
    cat("Dual-axis plot saved to:", output_path, "\n")
  }

  p
}


plot_single_path <- function(
    n_days = 250,
    seed = 123,
    asset_means = c(0.0003, 0.0007, 0.001),
    asset_sds = c(0.01, 0.015, 0.02),
    output_path = NULL) {

  # Replicate single portfolio path for visualization
  set.seed(seed)

  returns_A <- rnorm(n_days, mean = asset_means[1], sd = asset_sds[1])
  returns_B <- rnorm(n_days, mean = asset_means[2], sd = asset_sds[2])
  returns_C <- rnorm(n_days, mean = asset_means[3], sd = asset_sds[3])

  prop_A <- rep(0, n_days)
  prop_B <- rep(0, n_days)
  prop_C <- rep(0, n_days)
  port_returns <- rep(0, n_days)

  prop_A[1] <- 1 / 3
  prop_B[1] <- 1 / 3
  prop_C[1] <- 1 / 3

  for (i in 2:n_days) {
    port_returns[i - 1] <-
      prop_A[i - 1] * returns_A[i - 1] +
      prop_B[i - 1] * returns_B[i - 1] +
      prop_C[i - 1] * returns_C[i - 1]

    size_A <- prop_A[i - 1] * (1 + returns_A[i - 1])
    size_B <- prop_B[i - 1] * (1 + returns_B[i - 1])
    size_C <- prop_C[i - 1] * (1 + returns_C[i - 1])

    total_size <- size_A + size_B + size_C

    prop_A[i] <- size_A / total_size
    prop_B[i] <- size_B / total_size
    prop_C[i] <- size_C / total_size
  }

  port_returns[n_days] <-
    prop_A[n_days] * returns_A[n_days] +
    prop_B[n_days] * returns_B[n_days] +
    prop_C[n_days] * returns_C[n_days]

  # Create tibble for plotting
  portfolio_df <- tibble(
    day = 1:n_days,
    prop_A = prop_A,
    prop_B = prop_B,
    prop_C = prop_C,
    port_returns = port_returns,
    cum_return = cumprod(1 + port_returns) - 1
  )

  # Reshape for proportion lines
  portfolio_long <- portfolio_df %>%
    select(day, prop_A, prop_B, prop_C) %>%
    pivot_longer(
      cols = starts_with("prop_"),
      names_to = "Asset",
      values_to = "Proportion"
    ) %>%
    mutate(Asset = str_replace(Asset, "prop_", ""))

  # Plot
  p <- ggplot(portfolio_long, aes(x = day, y = Proportion, color = Asset)) +
    geom_line(linewidth = 1) +
    scale_color_brewer(palette = "Set2") +
    labs(
      title = "Portfolio Proportions Over Time (Single Realization)",
      x = "Trading Day",
      y = "Proportion"
    ) +
    theme_minimal() +
    theme(
      legend.position = "top",
      legend.direction = "horizontal",
      plot.title = element_text(size = 14, face = "bold"),
      panel.grid.minor = element_blank()
    )

  if (!is.null(output_path)) {
    ggsave(output_path, p, width = 8, height = 5, dpi = 300)
    cat("Single path plot saved to:", output_path, "\n")
  }

  p
}
