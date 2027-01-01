# Housing Affordability Index (HAI)

Ratio between household income and the income required to finance a
property, times 100. An HAI of 100 means the household earns exactly the
qualifying income; above 100 it has room to spare.

## Usage

``` r
calc_hai(
  price,
  income,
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

  Property price (e.g. a median price). Vectorized.

- income:

  Monthly household income (e.g. a median income). Vectorized.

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

Numeric vector of index values.

## Examples

``` r
calc_hai(price = 400000, income = 8000, i = 0.10)
#> [1] 69.75499

# Same market under different rates
calc_hai(price = 400000, income = 8000, i = c(0.08, 0.10, 0.12))
#> [1] 81.41724 69.75499 61.14178
```
