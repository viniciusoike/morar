# First-payment factor

First monthly payment, excluding insurance and fees, per unit of debt:
`payment = debt * factor`.

## Usage

``` r
payment_factor(rate_m, n = 360, method = c("sac", "price", "mixed"))
```

## Arguments

- rate_m:

  Monthly interest rate (decimal).

- n:

  Loan term in months. Default `360` (30 years).

- method:

  Amortization method: `"sac"` (constant amortization, default),
  `"price"` (constant payment) or `"mixed"` (average of SAC and Price
  payments, the *Sistema de Amortização Misto*).

## Value

Numeric vector.

## Examples

``` r
payment_factor(annual_to_monthly(0.10), n = 360)
#> [1] 0.01075192
payment_factor(annual_to_monthly(0.10), n = 360, method = "price")
#> [1] 0.008458908
```
