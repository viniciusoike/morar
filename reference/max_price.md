# Maximum financeable property price for a given income

Inverts
[`min_income()`](https://viniciusoike.github.io/morar/reference/min_income.md):
the highest property price whose first payment fits within `pti` of the
given monthly income. When `cash` is supplied, the price must also fit
the available down payment. The lower limit binds. The loan-to-value
ratio stays fixed; unused cash does not reduce the loan. Purchase taxes,
registration and other upfront costs are not included. Returns `0` when
the income does not cover the administrative fee.

## Usage

``` r
max_price(
  income,
  i,
  ltv = NULL,
  n = 360,
  pti = 0.3,
  method = c("sac", "price", "mixed"),
  rate_type = c("effective", "nominal"),
  mip_rate = 0,
  dfi_rate = 0,
  admin_fee = 0,
  cash = NULL
)
```

## Arguments

- income:

  Monthly household income. Vectorized.

- i:

  Annual interest rate in decimal form (e.g. `0.10`). These fixed-rate
  calculations do not adjust the balance for TR or IPCA.

- ltv:

  Loan-to-value ratio, in (0, 1\]. `NULL` (default) uses
  [`default_ltv()`](https://viniciusoike.github.io/morar/reference/default_ltv.md)
  for the chosen `method`.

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

- cash:

  Cash available for the down payment, in reais. `NULL` (default)
  applies no cash constraint. Vectorized; may be zero.

## Value

Numeric vector of maximum property prices.

## Examples

``` r
max_price(10000, i = 0.10)
#> [1] 348775

# Over an income distribution
max_price(c(3000, 6000, 12000), i = c(0.05, 0.07, 0.10))
#> [1] 164188 266843 418530
```
