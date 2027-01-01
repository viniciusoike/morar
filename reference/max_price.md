# Maximum property price for a given income

The highest property price whose first payment fits within `pti` of the
given monthly income.

## Usage

``` r
max_price(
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

Numeric vector of maximum property prices.

## Details

Without `cash`, the loan finances exactly `ltv` of the price and the
household is assumed to have the down payment. This inverts
[`min_income()`](https://viniciusoike.github.io/morar/reference/min_income.md).
The result is `0` when the income does not cover the administrative fee.

With `cash`, the household puts all of it into the purchase and borrows
the rest, up to `ltv` of the price. Cash can therefore raise the price
above the result without `cash`, or lower it when the down payment is
too small. The price is never below `cash`, because the household can
buy without a loan. Purchase taxes, registration and other upfront costs
are not included, so subtract them from `cash` first.

## Examples

``` r
max_price(10000, i = 0.10)
#> [1] 348775

# Put savings of R$ 90,000 into the purchase
max_price(10000, i = 0.10, cash = 90000)
#> [1] 369020

# Over an income distribution
max_price(c(3000, 6000, 12000), i = c(0.05, 0.07, 0.10))
#> [1] 164188 266843 418530
```
