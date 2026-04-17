# Monte Carlo Portfolio Simulation

## Problem

A 250-day portfolio consisting of three assets (A, B, C) with independent normal return distributions. How are cumulative returns distributed across many realizations? Does the distribution match normal assumptions? What is the downside risk (Value at Risk)?

## Approach

Monte Carlo simulation via 1000 independent paths over 250 trading days. Each path:

1. Draws daily returns from asset-specific normal distributions
2. Rebalances proportions daily: `prop[t] = (size[t-1] * (1 + return[t-1])) / total_size[t-1]`
3. Computes daily portfolio return as weighted sum
4. Tracks cumulative return via compounding

Tests normality of cumulative return distribution using Jarque-Bera and Anderson-Darling tests. Visualizes distribution fit with overlaid normal curve. Computes risk metrics: Value at Risk (5th percentile) and Expected Shortfall (mean of worst 5%).

## Results

Mean cumulative return: ~18.6% over 250 days (95% CI: 17.5%–19.8%) from 1000 simulations.

**Distribution shape**: Histogram shows rough bell curve with slight right skew and no extreme outliers.

**Normality test outcome**: Both Jarque-Bera and Anderson-Darling tests reject normality (p < 2.2e-16). Q-Q plot confirms S-shaped departure: elevated right tail and compressed left tail reveal positive skewness and excess kurtosis.

**Practical implications**:
- Normal-assumption models (e.g., Sharpe ratio, parametric VaR) are unsafe for distribution inference
- Mean CI is valid via Central Limit Theorem (large n)
- Use empirical quantiles for risk metrics; consider heavier-tailed models for better tail behavior

## Data Sources

Synthetic. Three assets with independent normal returns:
- Asset A: μ=0.03%, σ=1.0%
- Asset B: μ=0.07%, σ=1.5%
- Asset C: μ=0.10%, σ=2.0%

Generated with `set.seed(123)` for reproducibility. No external data required.

## Project Structure

```
monte-carlo-portfolio-simulation/
├── main.R                    # Entry point: runs full analysis
├── src/
│   ├── simulate_returns.R    # Monte Carlo path generation
│   ├── plot_distributions.R  # Plotting functions
│   ├── compute_summary.R     # Summary statistics & risk metrics
│   └── test_normality.R      # Normality tests & Q-Q plot
├── output/
│   ├── return_distribution.png   # Cumulative return histogram (if generated)
│   ├── single_path_proportions.png
│   └── qq_plot.png           # Q-Q plot for normality
├── README.md                 # This file
├── LICENSE                   # MIT License
└── .gitignore
```

## Usage

### Run full analysis

```r
source("main.R")
```

Runs simulation, prints summary statistics, generates plots, and tests normality.

### Run modules individually

```r
source("src/simulate_returns.R")
results <- simulate_portfolio_paths(n_portfolios = 1000)

source("src/compute_summary.R")
compute_summary_statistics(results)
compute_risk_metrics(results)

source("src/test_normality.R")
test_normality(results$cum_return)

source("src/plot_distributions.R")
plot_return_histogram(results)
```

### Requirements

R 4.0+

**Packages**:
- tidyverse (ggplot2, dplyr, tidyr, purrr)
- scales
- glue
- tseries (Jarque-Bera test)
- nortest (Anderson-Darling test)

Install via:
```r
install.packages(c("tidyverse", "scales", "glue", "tseries", "nortest"))
```

## Tech Stack

- **Language**: R
- **Visualization**: ggplot2, scales
- **Data wrangling**: dplyr, tidyr, purrr
- **Statistical tests**: tseries, nortest

## Limitations

- **Normality assumption**: Asset returns assumed independent normal; real returns exhibit fat tails, autocorrelation, and volatility clustering
- **Stationarity**: Parameters fixed over time; real markets show regime changes and time-varying volatility
- **No costs**: Ignores transaction costs, taxes, slippage
- **Daily rebalancing**: Assumes frictionless, costless daily rebalancing
- **Discrete rebalancing**: Does not model continuous-time dynamics
- **Single portfolio**: Fixed three-asset composition; no portfolio optimization or alternative allocations

Realistic extensions: GARCH models, empirical tail distributions, regime-switching models, transaction cost modeling.

# License

MIT
