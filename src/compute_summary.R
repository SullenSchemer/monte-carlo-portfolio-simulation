# Compute summary statistics and risk metrics
#
# Calculates mean, median, Value at Risk (VaR) at 5th percentile,
# and Expected Shortfall (conditional VaR) for portfolio returns.

library(tidyverse)

compute_summary_statistics <- function(simulation_results) {
  cat("\n=== Summary Statistics ===\n\n")

  # Central tendency and spread for asset proportions
  summary_stats <- simulation_results %>%
    summarise(
      median_prop_A = median(final_prop_A),
      mean_prop_A = mean(final_prop_A),
      median_prop_B = median(final_prop_B),
      mean_prop_B = mean(final_prop_B),
      median_prop_C = median(final_prop_C),
      mean_prop_C = mean(final_prop_C),
      median_cum_return = median(cum_return),
      mean_cum_return = mean(cum_return)
    ) %>%
    round(4)

  print(summary_stats)

  invisible(summary_stats)
}


compute_risk_metrics <- function(simulation_results) {
  cat("\n=== Risk Metrics ===\n\n")

  # Value at Risk: 5th percentile
  var_5pct <- quantile(simulation_results$cum_return, 0.05)
  cat("5% Value at Risk:", round(var_5pct * 100, 2), "%\n")
  cat("  Interpretation: 5% probability of loss exceeding this amount\n\n")

  # Expected Shortfall: mean of worst 5%
  worst_5pct <- simulation_results$cum_return[
    simulation_results$cum_return <= var_5pct
  ]
  es_5pct <- mean(worst_5pct)
  cat("Expected Shortfall (5%):", round(es_5pct * 100, 2), "%\n")
  cat("  Interpretation: Expected loss given worst-case 5% scenario\n\n")

  invisible(list(var_5pct = var_5pct, es_5pct = es_5pct))
}


compute_confidence_interval <- function(simulation_results) {
  cat("\n=== Confidence Interval (95%) ===\n\n")

  mean_return <- mean(simulation_results$cum_return)
  sd_return <- sd(simulation_results$cum_return)
  n <- nrow(simulation_results)
  se_return <- sd_return / sqrt(n)

  ci_lower <- mean_return - 1.96 * se_return
  ci_upper <- mean_return + 1.96 * se_return

  ci_tibble <- tibble(
    mean = mean_return,
    lower_95 = ci_lower,
    upper_95 = ci_upper
  )

  cat("Mean return:", round(mean_return * 100, 2), "%\n")
  cat("95% CI: [", round(ci_lower * 100, 2), "%, ",
    round(ci_upper * 100, 2), "%]\n\n",
    sep = ""
  )
  cat("Interpretation: With 95% confidence, true population mean\n")
  cat("lies in this interval. Valid via CLT for large n.\n")

  invisible(ci_tibble)
}
