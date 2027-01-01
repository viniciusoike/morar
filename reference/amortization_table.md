# Full amortization schedule

Month-by-month schedule for a single loan under SAC, Price or mixed
amortization, including insurance and fees.

## Usage

``` r
amortization_table(
  price,
  i,
  ...,
  ltv = 0.8,
  n = 360,
  method = "sac",
  rate_type = "effective",
  mip_rate = 0,
  dfi_rate = 0,
  admin_fee = 0
)
```

## Arguments

- price:

  Property price (scalar).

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

A tibble of class `morar_schedule` with one row per month and columns
`period`, `balance_start`, `interest`, `principal`, `charges` (MIP, DFI
and the administrative fee), `payment` (interest, principal and charges)
and `balance_end`. Loan parameters and totals are stored in the `loan`
attribute.

## Examples

``` r
sched <- amortization_table(500000, i = 0.10)
sched
#> SAC schedule: R$ 400.000,00 over 360 months at 10% a.a. (effective)
#> First payment R$ 4.300,77 | last R$ 1.119,97 | total interest R$ 575.732,94
#> # A tibble: 360 × 7
#>    period balance_start interest principal charges payment balance_end
#>     <int>         <dbl>    <dbl>     <dbl>   <dbl>   <dbl>       <dbl>
#>  1      1       400000     3190.     1111.       0   4301.     398889.
#>  2      2       398889.    3181.     1111.       0   4292.     397778.
#>  3      3       397778.    3172.     1111.       0   4283.     396667.
#>  4      4       396667.    3163.     1111.       0   4274.     395556.
#>  5      5       395556.    3154.     1111.       0   4265.     394444.
#>  6      6       394444.    3145.     1111.       0   4256.     393333.
#>  7      7       393333.    3136.     1111.       0   4248.     392222.
#>  8      8       392222.    3128.     1111.       0   4239.     391111.
#>  9      9       391111.    3119.     1111.       0   4230.     390000 
#> 10     10       390000     3110.     1111.       0   4221.     388889.
#> # ℹ 350 more rows

# Compare methods
sac <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "sac")
price <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "price")
sum(price$interest) - sum(sac$interest)
#> [1] 212056.1
```
