# Loan summary

All affordability components for one or more properties, as a tibble.

## Usage

``` r
loan_summary(
  price,
  i,
  ...,
  ltv = 0.8,
  n = 360,
  pti = 0.3,
  method = "sac",
  rate_type = "effective",
  mip_rate = 0,
  dfi_rate = 0,
  admin_fee = 0
)
```

## Arguments

- price:

  Property price. Vectorized.

- i:

  Annual interest rate in decimal form (e.g. `0.10`). These fixed-rate
  calculations do not adjust the balance for TR or IPCA.

- ...:

  Must be empty. The arguments after `...` must be named.

- ltv:

  Loan-to-value ratio: the share of the price that the loan finances, in
  (0, 1\]. Default `0.8` for every `method`. Lenders may set a lower
  limit for some methods; see
  [`caixa_ltv()`](https://viniciusoike.github.io/morar/reference/caixa_ltv.md).

- n:

  Loan term in months. Default `360` (30 years).

- pti:

  Maximum payment-to-income ratio: the share of monthly income the first
  payment may take, in (0, 1\]. Default `0.3`.

- method:

  Amortization method: `"sac"` (constant amortization, default),
  `"price"` (constant payment) or `"mixed"` (average of SAC and Price
  payments, the *Sistema de Amortização Misto*).

- rate_type:

  How `i` is quoted: `"effective"` (default) or `"nominal"`. See
  [`annual_to_monthly()`](https://viniciusoike.github.io/morar/reference/annual_to_monthly.md).

- mip_rate:

  Monthly death and disability insurance (MIP) rate, applied to the
  outstanding loan balance. Default `0`.

- dfi_rate:

  Monthly property damage insurance (DFI) rate, applied to the property
  price. Default `0`.

- admin_fee:

  Monthly administrative fee in reais. Default `0`.

## Value

A tibble with one row per property and columns `price`, `down_payment`,
`loan`, `charges` (first-month insurance and fees), `first_payment`,
`min_income`, `rate_monthly`, `n` and `method`.

## Examples

``` r
loan_summary(c(300000, 500000), i = 0.10)
#> # A tibble: 2 × 9
#>    price down_payment   loan charges first_payment min_income rate_monthly     n
#>    <dbl>        <dbl>  <dbl>   <dbl>         <dbl>      <dbl>        <dbl> <dbl>
#> 1 300000        60000 240000       0         2580.      8602.      0.00797   360
#> 2 500000       100000 400000       0         4301.     14336.      0.00797   360
#> # ℹ 1 more variable: method <chr>
```
