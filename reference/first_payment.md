# First monthly payment for a property

The first payment of the loan, including insurance and fees. Banks check
this payment against income for credit approval. Under SAC it is the
*highest* payment of the schedule.

## Usage

``` r
first_payment(
  price,
  i,
  ltv = NULL,
  n = 360,
  method = c("sac", "price", "mixed"),
  rate_type = c("effective", "nominal"),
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

- ltv:

  Loan-to-value ratio, in (0, 1\]. `NULL` (default) uses
  [`default_ltv()`](https://viniciusoike.github.io/morar/reference/default_ltv.md)
  for the chosen `method`.

- n:

  Loan term in months. Default `360` (30 years).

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

Numeric vector of first-month payments.

## Examples

``` r
first_payment(c(300000, 500000), i = 0.10)
#> [1] 2580.460 4300.767
first_payment(500000, i = 0.10, mip_rate = 0.0003, admin_fee = 25)
#> [1] 4445.767
```
