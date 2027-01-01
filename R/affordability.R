#' Shared loan arguments
#'
#' @param ... Must be empty. The arguments after `...` must be named.
#' @param i Annual interest rate in decimal form (e.g. `0.10`). These
#'   fixed-rate calculations do not adjust the balance for TR or IPCA.
#' @param ltv Loan-to-value ratio: the share of the price that the loan
#'   finances, in (0, 1]. Default `0.8` for every `method`. Lenders may set a
#'   lower limit for some methods; see [caixa_ltv()].
#' @param n Loan term in months. Default `360` (30 years).
#' @param pti Maximum payment-to-income ratio: the share of monthly income
#'   the first payment may take, in (0, 1]. Default `0.3`.
#' @param method Amortization method: `"sac"` (constant amortization, default),
#'   `"price"` (constant payment) or `"mixed"` (average of SAC and Price
#'   payments, the *Sistema de Amortização Misto*).
#' @param rate_type How `i` is quoted: `"effective"` (default) or `"nominal"`.
#'   See [annual_to_monthly()].
#' @param mip_rate Monthly death and disability insurance (MIP) rate, applied
#'   to the outstanding loan balance. Default `0`.
#' @param dfi_rate Monthly property damage insurance (DFI) rate, applied to
#'   the property price. Default `0`.
#' @param admin_fee Monthly administrative fee in reais. Default `0`.
#'
#' @details
#' Affordability is evaluated at the **first** payment, which is the highest
#' one under SAC. The calculation assumes a fixed monthly interest rate; it
#' does not model indexation of the outstanding balance or determine bank
#' approval. The first payment includes MIP, DFI and the administrative fee.
#' MIP rates depend on the borrower's age, so charges default to zero.
#'
#' All numeric arguments are vectorized and recycled to a common length
#' following tidyverse recycling rules (length 1 or the common length), so the
#' functions can be used directly inside `dplyr::mutate()`.
#'
#' @name loan-args
#' @keywords internal
NULL

#' Caixa loan-to-value limit by amortization method
#'
#' Caixa SBPE convention checked in September 2026: 80% for SAC and 70% for
#' Price. The mixed method uses the Price limit. The other functions do not
#' apply these limits on their own; pass the result as `ltv` to use them.
#'
#' @inheritParams loan-args
#'
#' @return A number in (0, 1].
#' @export
#' @examples
#' caixa_ltv("sac")
#' min_income(500000, i = 0.10, ltv = caixa_ltv("price"), method = "price")
caixa_ltv <- function(method = "sac") {
  method <- check_choice(method, names(caixa_ltv_limits))
  return(caixa_ltv_limits[[method]])
}

# Caixa SBPE limits, checked 2026-09-30. Update when the rules change.
caixa_ltv_limits <- c(sac = 0.8, price = 0.7, mixed = 0.7)

#' First monthly payment for a property
#'
#' The first payment of the loan, including insurance and fees. Banks check
#' this payment against income for credit approval. Under SAC it is the
#' *highest* payment of the schedule.
#'
#' @param price Property price. Vectorized.
#' @inheritParams loan-args
#'
#' @return Numeric vector of first-month payments.
#' @export
#' @examples
#' first_payment(c(300000, 500000), i = 0.10)
#' first_payment(500000, i = 0.10, mip_rate = 0.0003, admin_fee = 25)
first_payment <- function(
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
) {
  rlang::check_dots_empty()
  check_positive(price)
  terms <- loan_terms(
    price = price,
    i = i,
    ltv = ltv,
    n = n,
    method = method,
    rate_type = rate_type,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  return(terms$price * terms$coef + terms$admin_fee)
}

#' Minimum income to finance a property
#'
#' Minimum monthly household income such that the first payment does not
#' exceed `pti` of income.
#'
#' @inheritParams first_payment
#' @inheritParams loan-args
#'
#' @return Numeric vector of minimum monthly incomes.
#' @seealso [max_price()] for the inverse, [loan_summary()] for all
#'   components at once.
#' @export
#' @examples
#' min_income(500000, i = 0.10)
#' min_income(c(250000, 350000, 500000), i = 0.10, method = "price")
min_income <- function(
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
) {
  rlang::check_dots_empty()
  check_positive(price)
  check_unit_interval(pti)
  terms <- loan_terms(
    price = price,
    pti = pti,
    i = i,
    ltv = ltv,
    n = n,
    method = method,
    rate_type = rate_type,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  return((terms$price * terms$coef + terms$admin_fee) / terms$pti)
}

#' Maximum property price for a given income
#'
#' The highest property price whose first payment fits within `pti` of the
#' given monthly income.
#'
#' Without `cash`, the loan finances exactly `ltv` of the price and the
#' household is assumed to have the down payment. This inverts [min_income()].
#' The result is `0` when the income does not cover the administrative fee.
#'
#' With `cash`, the household puts all of it into the purchase and borrows the
#' rest, up to `ltv` of the price. Cash can therefore raise the price above the
#' result without `cash`, or lower it when the down payment is too small. The
#' price is never below `cash`, because the household can buy without a loan.
#' Purchase taxes, registration and other upfront costs are not included, so
#' subtract them from `cash` first.
#'
#' @param income Monthly household income. Vectorized.
#' @param cash Cash available for the purchase, in reais. `NULL` (default)
#'   assumes the household has the down payment that `ltv` requires.
#'   Vectorized; may be zero.
#' @param ltv Loan-to-value ratio, in (0, 1]. The share of the price that the
#'   loan finances, or the largest share allowed when `cash` is given. Default
#'   `0.8` for every `method`. Lenders may set a lower limit for some methods;
#'   see [caixa_ltv()].
#' @inheritParams min_income
#'
#' @return Numeric vector of maximum property prices.
#' @export
#' @examples
#' max_price(10000, i = 0.10)
#'
#' # Put savings of R$ 90,000 into the purchase
#' max_price(10000, i = 0.10, cash = 90000)
#'
#' # Over an income distribution
#' max_price(c(3000, 6000, 12000), i = c(0.05, 0.07, 0.10))
max_price <- function(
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
) {
  rlang::check_dots_empty()
  terms <- max_price_terms(
    income = income,
    cash = cash,
    pti = pti,
    i = i,
    ltv = ltv,
    n = n,
    method = method,
    rate_type = rate_type,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  return(terms$price)
}

#' Maximum loan amount for a given income
#'
#' The loan behind [max_price()]: `ltv` times the price without `cash`, or the
#' price minus `cash` when it is given.
#'
#' @inheritParams max_price
#'
#' @return Numeric vector of maximum loan amounts.
#' @export
#' @examples
#' max_loan(10000, i = 0.10)
max_loan <- function(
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
) {
  rlang::check_dots_empty()
  terms <- max_price_terms(
    income = income,
    cash = cash,
    pti = pti,
    i = i,
    ltv = ltv,
    n = n,
    method = method,
    rate_type = rate_type,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  return(terms$loan)
}

#' Loan summary
#'
#' All affordability components for one or more properties, as a tibble.
#'
#' @inheritParams min_income
#'
#' @return A tibble with one row per property and columns `price`,
#'   `down_payment`, `loan`, `charges` (first-month insurance and fees),
#'   `first_payment`, `min_income`, `rate_monthly`, `n` and `method`.
#' @export
#' @examples
#' loan_summary(c(300000, 500000), i = 0.10)
loan_summary <- function(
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
) {
  rlang::check_dots_empty()
  check_positive(price)
  check_unit_interval(pti)
  terms <- loan_terms(
    price = price,
    pti = pti,
    i = i,
    ltv = ltv,
    n = n,
    method = method,
    rate_type = rate_type,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  loan <- terms$price * terms$ltv
  insurance <- loan * terms$mip_rate + terms$price * terms$dfi_rate
  payment <- terms$price * terms$coef + terms$admin_fee

  return(tibble::tibble(
    price = terms$price,
    down_payment = terms$price - loan,
    loan = loan,
    charges = insurance + terms$admin_fee,
    first_payment = payment,
    min_income = payment / terms$pti,
    rate_monthly = terms$rate_m,
    n = terms$n,
    method = terms$method
  ))
}

# Validates the shared loan arguments, recycles them together with the
# vectors passed in `...`, and adds the monthly rate (`rate_m`) and the
# first-payment cost per R$ 1 of debt (`loan_cost`) and of price (`coef`),
# excluding the flat fee. Every affordability function is a rearrangement of
# `first_payment = price * coef + admin_fee`.
loan_terms <- function(
  ...,
  i,
  ltv,
  n,
  method,
  rate_type,
  mip_rate,
  dfi_rate,
  admin_fee,
  call = rlang::caller_env()
) {
  method <- check_choice(method, c("sac", "price", "mixed"), call = call)
  rate_type <- check_choice(rate_type, c("effective", "nominal"), call = call)
  check_rate(i, call = call)
  check_unit_interval(ltv, call = call)
  check_term(n, call = call)
  check_non_negative(mip_rate, call = call)
  check_non_negative(dfi_rate, call = call)
  check_non_negative(admin_fee, call = call)

  terms <- vctrs::vec_recycle_common(
    ...,
    i = i,
    ltv = ltv,
    n = n,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee,
    .call = call
  )
  terms$method <- method
  terms$rate_m <- annual_to_monthly(terms$i, rate_type)
  terms$loan_cost <- payment_factor(terms$rate_m, terms$n, method) +
    terms$mip_rate
  terms$coef <- terms$ltv * terms$loan_cost + terms$dfi_rate
  return(terms)
}

# First monthly payment per R$ 1 of debt, excluding insurance and fees.
# `-expm1(-n * log1p(r))` is `1 - (1 + r)^-n`, accurate for rates near zero.
payment_factor <- function(rate_m, n, method) {
  sac <- 1 / n + rate_m
  price <- ifelse(rate_m == 0, 1 / n, rate_m / -expm1(-n * log1p(rate_m)))
  return(switch(method, sac = sac, price = price, mixed = (sac + price) / 2))
}

# Adds the highest affordable `price` and its `loan` to the loan terms, for
# max_price() and max_loan(). The shared loan arguments go through `...`.
max_price_terms <- function(
  income,
  cash,
  pti,
  ...,
  call = rlang::caller_env()
) {
  check_positive(income, call = call)
  check_unit_interval(pti, call = call)
  if (!is.null(cash)) {
    check_non_negative(cash, call = call)
  }
  terms <- loan_terms(
    income = income,
    cash = cash,
    pti = pti,
    ...,
    call = call
  )
  budget <- terms$income * terms$pti - terms$admin_fee
  if (is.null(cash)) {
    terms$price <- pmax(budget / terms$coef, 0)
    terms$loan <- terms$price * terms$ltv
    return(terms)
  }

  # The price is `cash + loan`, so the first payment is
  # `loan * (loan_cost + dfi_rate) + cash * dfi_rate + admin_fee`. The loan is
  # zero when income supports none: the household buys with cash alone.
  income_limit <- (budget - terms$cash * terms$dfi_rate) /
    (terms$loan_cost + terms$dfi_rate)
  ltv_limit <- ifelse(
    terms$ltv == 1,
    Inf,
    terms$cash * terms$ltv / (1 - terms$ltv)
  )
  terms$loan <- pmin(pmax(income_limit, 0), ltv_limit)
  terms$price <- terms$cash + terms$loan
  return(terms)
}
