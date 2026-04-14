# Simulate portfolio returns via Monte Carlo
#
# Generates 1000 independent portfolio paths over 250 trading days.
# Each path rebalances asset proportions daily based on returns.
# Assets follow independent normal distributions with fixed parameters.

library(tidyverse)
library(purrr)

simulate_portfolio_paths <- function(
    n_days = 250,
    n_portfolios = 1000,
    seed = 123,
    asset_means = c(0.0003, 0.0007, 0.001),
    asset_sds = c(0.01, 0.015, 0.02)) {

  set.seed(seed)

  results_list <- vector("list", length = n_portfolios)

  for (j in seq_len(n_portfolios)) {
    # Generate random returns for three assets over n_days
    returns_A <- rnorm(n_days, mean = asset_means[1], sd = asset_sds[1])
    returns_B <- rnorm(n_days, mean = asset_means[2], sd = asset_sds[2])
    returns_C <- rnorm(n_days, mean = asset_means[3], sd = asset_sds[3])

    # Initialize proportion vectors
    prop_A <- rep(0, n_days)
    prop_B <- rep(0, n_days)
    prop_C <- rep(0, n_days)
    port_returns <- rep(0, n_days)

    # Equal-weight initial proportions
    prop_A[1] <- 1 / 3
    prop_B[1] <- 1 / 3
    prop_C[1] <- 1 / 3

    # Daily rebalancing loop
    for (i in 2:n_days) {
      # Weighted portfolio return for day i-1
      port_returns[i - 1] <-
        prop_A[i - 1] * returns_A[i - 1] +
        prop_B[i - 1] * returns_B[i - 1] +
        prop_C[i - 1] * returns_C[i - 1]

      # Asset sizes after returns
      size_A <- prop_A[i - 1] * (1 + returns_A[i - 1])
      size_B <- prop_B[i - 1] * (1 + returns_B[i - 1])
      size_C <- prop_C[i - 1] * (1 + returns_C[i - 1])

      total_size <- size_A + size_B + size_C

      # Renormalize proportions
      prop_A[i] <- size_A / total_size
      prop_B[i] <- size_B / total_size
      prop_C[i] <- size_C / total_size
    }

    # Final day return
    port_returns[n_days] <-
      prop_A[n_days] * returns_A[n_days] +
      prop_B[n_days] * returns_B[n_days] +
      prop_C[n_days] * returns_C[n_days]

    # Cumulative return over period
    cum_return <- prod(1 + port_returns) - 1

    # Store results for this path
    results_list[[j]] <- tibble(
      portfolio = j,
      last_return = port_returns[n_days],
      final_prop_A = prop_A[n_days],
      final_prop_B = prop_B[n_days],
      final_prop_C = prop_C[n_days],
      cum_return = cum_return
    )
  }

  # Combine all paths into single tibble
  map_dfr(results_list, identity)
}
