# Rules shared by the exported functions. Each rule loops over every function
# it applies to, so a new argument only needs a pair of valid values here.

values <- list(
  price = c(5e5, 3e5),
  income = c(12000, 8000),
  i = c(0.10, 0.08),
  ltv = c(0.7, 0.8),
  n = c(360, 240),
  pti = c(0.3, 0.25),
  mip_rate = c(0, 0.0003),
  dfi_rate = c(0, 0.0001),
  admin_fee = c(0, 25),
  cash = c(2e5, 9e4),
  annual_factor = c(12, 40 / 3),
  pir = c(4, 6)
)
choices <- list(
  method = c("sac", "price", "mixed"),
  rate_type = c("effective", "nominal")
)

# Functions with `...` after the main arguments.
loan_functions <- c(
  "min_income",
  "first_payment",
  "loan_summary",
  "amortization_table",
  "max_price",
  "max_loan",
  "calc_hai"
)
exported <- c(
  loan_functions,
  "calc_pir",
  "pir_category",
  "annual_to_monthly",
  "caixa_ltv"
)

# The shortest valid call to each function.
minimal_args <- function(fn) {
  main <- intersect(
    c("price", "income", "i", "annual_factor", "pir"),
    names(formals(fn))
  )
  lapply(values[main], `[[`, 1)
}

# `cash` switches max_price() and max_loan() to another calculation, so they
# are also tested with it.
numeric_calls <- c(
  lapply(setdiff(exported, "caixa_ltv"), function(fn) {
    list(fn = fn, args = minimal_args(fn))
  }),
  lapply(c("max_price", "max_loan"), function(fn) {
    list(fn = fn, args = c(minimal_args(fn), cash = 2e5))
  })
)
vector_calls <- Filter(\(x) x$fn != "amortization_table", numeric_calls)

numeric_args <- function(fn) intersect(names(formals(fn)), names(values))

# The error names `fn`, every argument in `args_named`, and nothing internal.
# Some of the wording comes from rlang, vctrs and cli, so the tests that use
# this skip on CRAN, where a change in those packages would look like a bug here.
expect_user_error <- function(fn, args, args_named, pattern = "") {
  label <- rlang::expr_deparse(rlang::call2(fn, !!!args), width = Inf)
  cnd <- rlang::catch_cnd(do.call(fn, args), "error")
  if (is.null(cnd)) {
    fail(paste(label, "did not throw an error."))
    return(invisible())
  }
  message <- rlang::cnd_message(cnd)
  expect_identical(
    rlang::as_label(conditionCall(cnd)[[1]]),
    fn,
    label = paste("the function named by the error of", label)
  )
  for (arg in args_named) {
    expect_match(message, paste0("`", arg, "`"), fixed = TRUE, info = label)
  }
  expect_match(message, pattern, info = label)
  expect_no_match(
    message,
    "\\b(rate_m|qualifying|factor|loan_terms|payment_factor|annual_to_monthly)\\b",
    info = label
  )
}

test_that("the package exports only the user-facing functions", {
  expect_setequal(getNamespaceExports("morar"), exported)
})

test_that("optional arguments come after the dots, in a fixed order", {
  rates <- c("method", "rate_type", "mip_rate", "dfi_rate", "admin_fee")
  payment <- c("price", "i", "...", "ltv", "n", rates)
  income <- c("price", "i", "...", "ltv", "n", "pti", rates)
  price <- c("income", "i", "...", "ltv", "n", "pti", rates, "cash")
  expect_named(formals(first_payment), payment)
  expect_named(formals(amortization_table), payment)
  expect_named(formals(min_income), income)
  expect_named(formals(loan_summary), income)
  expect_named(formals(max_price), price)
  expect_named(formals(max_loan), price)
  expect_named(formals(calc_hai), append(income, "income", after = 1))

  expect_named(formals(calc_pir), c("price", "income", "annual_factor"))
  expect_named(formals(pir_category), "pir")
  expect_named(formals(annual_to_monthly), c("i", "rate_type"))
  expect_named(formals(caixa_ltv), "method")
})

test_that("unnamed and misspelled optional arguments are errors", {
  skip_on_cran()
  for (fn in loan_functions) {
    for (extra in list(list(0.7), list(ltvv = 0.7))) {
      args <- c(minimal_args(fn), extra)
      expect_user_error(fn, args, "...", "must be empty")
    }
  }
})

test_that("method and rate_type default to a single string", {
  for (fn in exported) {
    for (arg in intersect(names(formals(fn)), names(choices))) {
      expect_identical(formals(fn)[[arg]], choices[[arg]][1], info = fn)
    }
  }
})

test_that("method and rate_type accept only a single string", {
  skip_on_cran()
  not_a_string <- list(
    # All the choices, in any order, must not stand for the first one.
    method = list(
      c("sac", "price", "mixed"),
      c("sac", "mixed", "price"),
      c("price", "sac", "mixed"),
      c("price", "mixed", "sac"),
      c("mixed", "sac", "price"),
      c("mixed", "price", "sac"),
      c("price", "sac"),
      c("price", "price")
    ),
    rate_type = list(
      c("effective", "nominal"),
      c("nominal", "effective"),
      c("nominal", "nominal")
    )
  )
  never_valid <- list(character(0), NA, NA_character_, 1, NULL)
  for (fn in exported) {
    for (arg in intersect(names(formals(fn)), names(choices))) {
      args <- minimal_args(fn)
      for (value in c(not_a_string[[arg]], never_valid)) {
        args[arg] <- list(value)
        expect_user_error(fn, args, arg, "single string")
      }
      args[[arg]] <- "other"
      expect_user_error(
        fn,
        args,
        arg,
        paste0('"', choices[[arg]], '"', collapse = ".*")
      )
    }
  }
})

test_that("invalid numbers, wrong types and NULL name the function and argument", {
  skip_on_cran()
  for (x in numeric_calls) {
    for (arg in numeric_args(x$fn)) {
      # A ratio can be any number, and a NULL `cash` is the default.
      bad <- c(
        list("a"),
        if (arg != "pir") list(-1),
        if (arg != "cash") list(NULL)
      )
      for (value in bad) {
        args <- x$args
        args[arg] <- list(value)
        expect_user_error(x$fn, args, arg)
      }
    }
  }
})

test_that("sizes that cannot be recycled name the function and both arguments", {
  skip_on_cran()
  for (x in Filter(\(x) length(numeric_args(x$fn)) > 1, vector_calls)) {
    for (pair in combn(numeric_args(x$fn), 2, simplify = FALSE)) {
      args <- x$args
      args[[pair[1]]] <- rep(values[[pair[1]]][1], 2)
      args[[pair[2]]] <- rep(values[[pair[2]]][1], 3)
      expect_user_error(x$fn, args, pair)
    }
  }
})

test_that("amortization_table names the argument that is not a scalar", {
  skip_on_cran()
  for (arg in numeric_args("amortization_table")) {
    args <- minimal_args("amortization_table")
    args[[arg]] <- values[[arg]]
    expect_user_error("amortization_table", args, arg, "one schedule")
  }
})

test_that("every numeric argument recycles and propagates missing values", {
  result <- function(fn, args) {
    out <- do.call(fn, args)
    if (is.data.frame(out)) out$min_income else out
  }
  for (x in Filter(\(x) x$fn != "pir_category", vector_calls)) {
    for (arg in numeric_args(x$fn)) {
      one <- vapply(
        values[[arg]],
        \(value) result(x$fn, replace(x$args, arg, value)),
        numeric(1)
      )
      expect_equal(
        result(x$fn, replace(x$args, arg, list(c(values[[arg]], NA)))),
        c(one, NA),
        info = paste(x$fn, arg)
      )
    }
  }
})

test_that("results for a loan with every optional argument stay the same", {
  expected <- list(
    sac = c(
      first_payment = 4846.666666667,
      min_income = 19386.666666667,
      max_price = 308503.283788455,
      max_price_cash = 415169.902912621,
      max_loan = 215952.298651918,
      max_loan_cash = 215169.902912621,
      calc_hai = 61.898211829
    ),
    price = c(
      first_payment = 3792.659373316,
      min_income = 15170.637493265,
      max_price = 394807.452747711,
      max_price_cash = 475604.550563310,
      max_loan = 276365.216923397,
      max_loan_cash = 275604.550563310,
      calc_hai = 79.100169689
    ),
    mixed = c(
      first_payment = 4319.663019991,
      min_income = 17278.652079966,
      max_price = 346360.120241278,
      max_price_cash = 441666.223524784,
      max_loan = 242452.084168895,
      max_loan_cash = 241666.223524784,
      calc_hai = 69.449861855
    )
  )
  for (m in names(expected)) {
    loan <- list(
      i = 0.11,
      ltv = 0.7,
      n = 240,
      method = m,
      rate_type = "nominal",
      mip_rate = 0.0003,
      dfi_rate = 0.0001,
      admin_fee = 25
    )
    with_pti <- c(loan, pti = 0.25)
    with_cash <- c(with_pti, cash = 2e5)
    actual <- c(
      first_payment = do.call(first_payment, c(5e5, loan)),
      min_income = do.call(min_income, c(5e5, with_pti)),
      max_price = do.call(max_price, c(12000, with_pti)),
      max_price_cash = do.call(max_price, c(12000, with_cash)),
      max_loan = do.call(max_loan, c(12000, with_pti)),
      max_loan_cash = do.call(max_loan, c(12000, with_cash)),
      calc_hai = do.call(calc_hai, c(5e5, 12000, with_pti))
    )
    expect_equal(actual, expected[[m]], info = m)
  }
})
