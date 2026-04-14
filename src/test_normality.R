# Test normality assumptions for cumulative portfolio returns
#
# Applies Jarque-Bera and Anderson-Darling tests plus Q-Q plot.
# Both tests reject normality when p-value < 0.05.

library(tseries)
library(nortest)
library(ggplot2)

test_normality <- function(returns, output_path = NULL) {
  cat("\n=== Normality Tests ===\n")

  # Jarque-Bera test
  jb_result <- jarque.bera.test(returns)
  cat("\nJarque-Bera Test:\n")
  print(jb_result)

  # Anderson-Darling test
  ad_result <- ad.test(returns)
  cat("\nAnderson-Darling Test:\n")
  print(ad_result)

  # Q-Q plot
  if (!is.null(output_path)) {
    png(filename = output_path, width = 600, height = 500)
    qqnorm(returns, main = "Q-Q Plot: Cumulative Returns vs Normal Distribution")
    qqline(returns, col = "red", lwd = 2)
    dev.off()
    cat("\nQ-Q plot saved to:", output_path, "\n")
  } else {
    qqnorm(returns, main = "Q-Q Plot: Cumulative Returns vs Normal Distribution")
    qqline(returns, col = "red", lwd = 2)
  }

  # Summary
  cat("\n=== Interpretation ===\n")
  cat("Jarque-Bera p-value:", round(jb_result$p.value, 6), "\n")
  cat("Anderson-Darling p-value:", round(ad_result$p.value, 6), "\n")

  if (jb_result$p.value < 0.05 || ad_result$p.value < 0.05) {
    cat("Result: Normality REJECTED (p < 0.05)\n")
    cat("  - Use empirical quantiles for risk metrics (VaR)\n")
    cat("  - Avoid normal-assumption models for distribution inference\n")
    cat("  - Mean CI via CLT is still valid with large n\n")
  } else {
    cat("Result: Normality NOT REJECTED (p >= 0.05)\n")
  }

  invisible(list(jb = jb_result, ad = ad_result))
}
