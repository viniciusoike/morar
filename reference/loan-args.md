# Shared loan arguments

Shared loan arguments

## Arguments

- ...:

  Must be empty. The arguments after `...` must be named.

- i:

  Annual interest rate in decimal form (e.g. `0.10`). These fixed-rate
  calculations do not adjust the balance for TR or IPCA.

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

## Details

Affordability is evaluated at the **first** payment, which is the
highest one under SAC. The calculation assumes a fixed monthly interest
rate; it does not model indexation of the outstanding balance or
determine bank approval. The first payment includes MIP, DFI and the
administrative fee. MIP rates depend on the borrower's age, so charges
default to zero.

All numeric arguments are vectorized and recycled to a common length
following tidyverse recycling rules (length 1 or the common length), so
the functions can be used directly inside `dplyr::mutate()`.
