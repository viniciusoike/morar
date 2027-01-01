# Changelog

## morar 0.3.0

- Added a vignette,
  [`vignette("morar")`](https://viniciusoike.github.io/morar/articles/morar.md),
  that works through one purchase from required income to affordability
  indices.
- Added an optional down-payment cash limit to
  [`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md)
  and
  [`max_loan()`](https://viniciusoike.github.io/morar/reference/max_loan.md).
- Clarified that affordability estimates use a fixed-rate, first-payment
  model and do not determine bank approval or model balance indexation.
- Rejected non-finite numeric inputs and missing scalar schedule inputs
  with explicit errors.
- Fixed printing part of an
  [`amortization_table()`](https://viniciusoike.github.io/morar/reference/amortization_table.md)
  schedule, which failed when columns were dropped and showed wrong
  totals when rows were dropped. The loan summary now appears only above
  a complete, unchanged schedule.

## morar 0.2.0

- Renamed `renda_minima()`, `inc_to_price()`, `emprestimo_max()` and
  `parcela_minima()` to
  [`min_income()`](https://viniciusoike.github.io/morar/reference/min_income.md),
  [`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md),
  [`max_loan()`](https://viniciusoike.github.io/morar/reference/max_loan.md)
  and
  [`first_payment()`](https://viniciusoike.github.io/morar/reference/first_payment.md).
- Renamed arguments and output columns to English: `p` to `price`,
  `renda` to `income`, `comp` to `pti`, and `method = "misto"` to
  `"mixed"`.
- Added `mip_rate`, `dfi_rate` and `admin_fee` to every affordability
  function.
  [`amortization_table()`](https://viniciusoike.github.io/morar/reference/amortization_table.md)
  gains `charges` and `total_payment` columns.
- Added
  [`default_ltv()`](https://viniciusoike.github.io/morar/reference/default_ltv.md).
  `ltv` now defaults to the Caixa SBPE limit for the chosen method.
- Added `annual_factor` to
  [`calc_pir()`](https://viniciusoike.github.io/morar/reference/calc_pir.md).
- Fixed
  [`min_income()`](https://viniciusoike.github.io/morar/reference/min_income.md)
  and
  [`calc_hai()`](https://viniciusoike.github.io/morar/reference/calc_hai.md)
  silently recycling `comp` with base R rules.
- Fixed
  [`loan_summary()`](https://viniciusoike.github.io/morar/reference/loan_summary.md)
  accepting `comp` outside (0, 1\].
- Fixed `n = Inf` passing validation.
- A bare `NA` rate now propagates instead of erroring.
- Rates above 100% a.a. are no longer rejected.

## morar 0.1.0

- First version, ported from an affordability project.
