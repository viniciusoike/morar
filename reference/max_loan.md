# Maximum loan amount for a given income

The loan behind
[`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md):
`ltv` times the price without `cash`, or the price minus `cash` when it
is given.

## Usage

``` r
max_loan(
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

- ...:

  Must be empty. The arguments after `...` must be named.

- ltv:

  Loan-to-value ratio, in (0, 1\]. The share of the price that the loan
  finances, or the largest share allowed when `cash` is given. Default
  `0.8` for every `method`. Lenders may set a lower limit for some
  methods; see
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

- cash:

  Cash available for the purchase, in reais. `NULL` (default) assumes
  the household has the down payment that `ltv` requires. Vectorized;
  may be zero.

## Value

Numeric vector of maximum loan amounts.

## Examples

``` r
max_loan(10000, i = 0.10)
#> [1] 279020
```
