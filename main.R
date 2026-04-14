# Monte Carlo Portfolio Simulation
# Entry point: Run full analysis end-to-end
#
# This script:
# 1. Simulates 1000 independent 250-day portfolio paths
# 2. Generates plots and summary statistics
# 3. Tests normality of return distribution
# 4. Computes risk metrics (VaR, Expected Shortfall)

library(tidyverse)

# Load analysis modules
source("src/simulate_returns.R")
source("src/plot_distributions.R")
source("src/compute_summary.R")
source("src/test_normality.R")

# Create output directory if needed
if (!dir.exists("output")) {
  dir.create("output")
}

# Run simulation
cat("Running Monte Carlo simulation (1000 paths, 250 days each)...\n")
simulation_results <- simulate_portfolio_paths(
  n_days = 250,
  n_portfolios = 1000,
  seed = 123,
  asset_means = c(0.0003, 0.0007, 0.001),
  asset_sds = c(0.01, 0.015, 0.02)
)

cat("Simulation complete. Results shape:", nrow(simulation_results), "x", ncol(simulation_results), "\n\n")

# Summary statistics
compute_summary_statistics(simulation_results)

# Risk metrics
compute_risk_metrics(simulation_results)

# Confidence interval
compute_confidence_interval(simulation_results)

# Generate plots
cat("\n=== Generating Plots ===\n\n")

plot_return_histogram(
  simulation_results,
  output_path = "output/return_distribution.png"
)

plot_single_path(
  output_path = "output/single_path_proportions.png"
)

# Normality tests
cat("\n")
test_normality(
  simulation_results$cum_return,
  output_path = "output/qq_plot.png"
)

cat("\n=== Analysis Complete ===\n")
cat("Output files saved to output/ directory.\n")
