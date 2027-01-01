# Changelog

## morar 0.3.0

- Added a vignette,
  [`vignette("morar")`](https://viniciusoike.github.io/morar/articles/morar.md),
  that works through one purchase from required income to affordability
  indices.
- Added an optional `cash` argument to
  [`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md)
  and
  [`max_loan()`](https://viniciusoike.github.io/morar/reference/max_loan.md).
  The household puts all of it into the purchase and borrows the rest,
  up to `ltv` of the price.
- Changed the default `ltv` to 0.8 for every method.
- Renamed `default_ltv()` to
  [`caixa_ltv()`](https://viniciusoike.github.io/morar/reference/caixa_ltv.md).
  It still returns the Caixa SBPE limits, which now apply only when
  passed as `ltv`.
- Changed `method` and `rate_type` to accept only a single string. The
  defaults are still `"sac"` and `"effective"`.
- Required names for the optional arguments of every function that takes
  loan terms, such as `min_income(500000, 0.10, ltv = 0.7)`.
- Removed the old `payment` column of
  [`amortization_table()`](https://viniciusoike.github.io/morar/reference/amortization_table.md),
  which held interest plus principal only.
- Renamed the `total_payment` column of
  [`amortization_table()`](https://viniciusoike.github.io/morar/reference/amortization_table.md)
  to `payment`. It includes insurance and fees.
- Renamed the `term` column of
  [`loan_summary()`](https://viniciusoike.github.io/morar/reference/loan_summary.md)
  to `n`.
- Removed `payment_factor()`. Use
  [`first_payment()`](https://viniciusoike.github.io/morar/reference/first_payment.md)
  instead.
- Fixed error messages that named a function the user did not call or an
  argument the user did not type.
- Added the “Impossibly unaffordable” category to
  [`pir_category()`](https://viniciusoike.github.io/morar/reference/pir_category.md),
  for ratios of 9.0 and over. Ratios are now rounded to one decimal
  before they are classified.
- Fixed
  [`amortization_table()`](https://viniciusoike.github.io/morar/reference/amortization_table.md)
  schedules that did not repay the loan at annual rates of 100% or more.
- Fixed Price and mixed results at rates very close to zero.
- Rejected matrices as numeric arguments.
- Fixed
  [`loan_summary()`](https://viniciusoike.github.io/morar/reference/loan_summary.md)
  showing tiny nonzero `charges` for loans without insurance or fees.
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
- Added `default_ltv()`. `ltv` now defaults to the Caixa SBPE limit for
  the chosen method.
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
