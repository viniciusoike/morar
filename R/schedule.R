#' Full amortization schedule
#'
#' Month-by-month schedule for a single loan under SAC, Price or mixed
#' amortization, including insurance and fees.
#'
#' @param price Property price (scalar).
#' @inheritParams loan-args
#'
#' @return A tibble of class `morar_schedule` with one row per month and
#'   columns `period`, `balance_start`, `interest`, `principal`, `charges`
#'   (MIP, DFI and the administrative fee), `payment` (interest, principal and
#'   charges) and `balance_end`. Loan parameters and totals are stored in the
#'   `loan` attribute.
#' @export
#' @examples
#' sched <- amortization_table(500000, i = 0.10)
#' sched
#'
#' # Compare methods
#' sac <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "sac")
#' price <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "price")
#' sum(price$interest) - sum(sac$interest)
amortization_table <- function(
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
  scalars <- list(
    price = price,
    i = i,
    ltv = ltv,
    n = n,
    mip_rate = mip_rate,
    dfi_rate = dfi_rate,
    admin_fee = admin_fee
  )
  not_scalar <- names(scalars)[lengths(scalars) != 1]
  if (length(not_scalar) > 0) {
    cli::cli_abort(
      c(
        "{.fn amortization_table} builds one schedule at a time.",
        "x" = "{.arg {not_scalar}} must have length 1.",
        ">" = "Use {.fn loan_summary} for many loans at once."
      )
    )
  }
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
  missing <- names(scalars)[vapply(scalars, anyNA, logical(1))]
  if (length(missing) > 0) {
    cli::cli_abort("{.arg {missing[[1]]}} must not be missing in a schedule.")
  }

  r <- terms$rate_m
  d0 <- price * ltv
  t <- seq_len(n)

  # SAC: constant principal, so the balance falls linearly.
  principal_sac <- rep(d0 / n, n)
  balance_sac <- d0 * (1 - (t - 1) / n)

  # Price: the balance is the present value of the remaining payments. Without
  # interest it is the same as SAC.
  if (r == 0) {
    principal_price <- principal_sac
    balance_price <- balance_sac
  } else {
    remaining <- n - t + 1
    annuity <- -expm1(-remaining * log1p(r)) # 1 - (1 + r)^-remaining
    principal_price <- d0 * r * (1 + r)^-remaining / annuity[1]
    balance_price <- d0 * annuity / annuity[1]
  }

  # Mixed: the average of the two.
  principal <- switch(
    method,
    sac = principal_sac,
    price = principal_price,
    mixed = (principal_sac + principal_price) / 2
  )
  balance_start <- switch(
    method,
    sac = balance_sac,
    price = balance_price,
    mixed = (balance_sac + balance_price) / 2
  )
  balance_end <- c(balance_start[-1], 0)
  interest <- r * balance_start
  charges <- mip_rate * balance_start + dfi_rate * price + admin_fee

  out <- tibble::tibble(
    period = t,
    balance_start = balance_start,
    interest = interest,
    principal = principal,
    charges = charges,
    payment = interest + principal + charges,
    balance_end = balance_end
  )
  attr(out, "loan") <- list(
    price = price,
    loan = d0,
    i = i,
    rate_monthly = r,
    n = n,
    ltv = ltv,
    method = method,
    rate_type = rate_type,
    total_interest = sum(out$interest),
    total_paid = sum(out$payment)
  )
  class(out) <- c("morar_schedule", class(out))
  return(out)
}

#' @export
print.morar_schedule <- function(x, ...) {
  if (is_full_schedule(x)) {
    print_loan_summary(x)
  }
  NextMethod()
  return(invisible(x))
}

# Subsetting and editing keep the class and the `loan` attribute, so check that
# every month is still there, in order, and that the amounts add up to the
# loan's totals. The tolerance allows for amounts rounded to cents.
is_full_schedule <- function(x) {
  loan <- attr(x, "loan")
  if (!all(c("period", "interest", "payment") %in% names(x))) {
    return(FALSE)
  }
  same_total <- function(amount, total) {
    return(isTRUE(all.equal(sum(amount), total, tolerance = 1e-6)))
  }
  return(
    identical(x$period, seq_len(loan$n)) &&
      same_total(x$interest, loan$total_interest) &&
      same_total(x$payment, loan$total_paid)
  )
}

print_loan_summary <- function(x) {
  info <- attr(x, "loan")
  fmt <- function(v) {
    format(
      round(v, 2),
      big.mark = ".",
      decimal.mark = ",",
      nsmall = 2,
      scientific = FALSE
    )
  }
  cli::cli_text(
    "{.strong {toupper(info$method)}} schedule: ",
    "R$ {fmt(info$loan)} over {info$n} months at ",
    "{round(100 * info$i, 2)}% a.a. ({info$rate_type})"
  )
  cli::cli_text(
    "First payment R$ {fmt(x$payment[1])} | ",
    "last R$ {fmt(x$payment[nrow(x)])} | ",
    "total interest R$ {fmt(sum(x$interest))}"
  )
  return(invisible(x))
}
