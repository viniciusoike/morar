test_that("annual_to_monthly handles effective and nominal rates", {
  expect_equal(annual_to_monthly(0.12, "nominal"), 0.01)
  expect_equal((1 + annual_to_monthly(0.10))^12 - 1, 0.10)
  expect_equal(annual_to_monthly(c(0, 0.12), "nominal"), c(0, 0.01))
})

test_that("rates above 100% a.a. are accepted, negative rates are not", {
  expect_no_error(min_income(500000, i = 1.5))
  expect_error(max_price(5000, i = c(0.1, -0.01)), "position\\(s\\) 2")
})

test_that("SAC first payment matches the hand calculation", {
  r <- annual_to_monthly(0.10)
  d <- 500000 * 0.7
  expect_equal(first_payment(500000, i = 0.10, ltv = 0.7), d / 360 + r * d)
})

test_that("Price payment matches the annuity formula", {
  r <- 0.01
  d <- 100000
  expected <- d * r / (1 - (1 + r)^-120)
  expect_equal(
    first_payment(
      d,
      i = 0.12,
      ltv = 1,
      n = 120,
      method = "price",
      rate_type = "nominal"
    ),
    expected
  )
})

test_that("zero interest reduces to straight-line repayment", {
  for (m in c("sac", "price", "mixed")) {
    expect_equal(
      first_payment(120000, i = 0, ltv = 1, n = 120, method = m),
      1000
    )
  }
})

test_that("every method finances 80% of the price by default", {
  for (m in c("sac", "price", "mixed")) {
    expect_equal(
      first_payment(500000, i = 0.1, method = m),
      first_payment(500000, i = 0.1, ltv = 0.8, method = m)
    )
    expect_equal(loan_summary(500000, i = 0.1, method = m)$loan, 400000)
    expect_equal(
      amortization_table(500000, i = 0.1, method = m)$balance_start[1],
      400000
    )
    expect_equal(
      max_loan(10000, i = 0.1, method = m),
      0.8 * max_price(10000, i = 0.1, method = m)
    )
  }
})

test_that("caixa_ltv returns the Caixa limit for the method", {
  expect_equal(caixa_ltv("sac"), 0.8)
  expect_equal(caixa_ltv("price"), 0.7)
  expect_equal(caixa_ltv("mixed"), 0.7)
})

test_that("charges add MIP on the loan, DFI on the price and a flat fee", {
  base <- first_payment(500000, i = 0.1, ltv = 0.8)
  with_charges <- first_payment(
    500000,
    i = 0.1,
    ltv = 0.8,
    mip_rate = 0.0002,
    dfi_rate = 0.0001,
    admin_fee = 25
  )
  expect_equal(with_charges - base, 0.0002 * 400000 + 0.0001 * 500000 + 25)
})

test_that("max_price is the exact inverse of min_income", {
  prices <- c(150000, 350000, 500000, 1e6)
  for (m in c("sac", "price", "mixed")) {
    incomes <- min_income(
      prices,
      i = 0.09,
      method = m,
      mip_rate = 0.0003,
      dfi_rate = 0.0001,
      admin_fee = 25
    )
    expect_equal(
      max_price(
        incomes,
        i = 0.09,
        method = m,
        mip_rate = 0.0003,
        dfi_rate = 0.0001,
        admin_fee = 25
      ),
      prices
    )
  }
})

test_that("max_price is zero when income does not cover the fixed fee", {
  expect_equal(max_price(50, i = 0.1, pti = 0.3, admin_fee = 25), 0)
})

test_that("scarce cash limits the price through the largest LTV", {
  expect_equal(max_price(10000, i = 0.10, ltv = 0.8, cash = 50000), 250000)
  expect_equal(max_loan(10000, i = 0.10, ltv = 0.8, cash = 50000), 200000)
  expect_equal(max_price(10000, i = 0.10, ltv = 0.8, cash = 0), 0)
  expect_equal(
    max_price(10000, i = 0.10, ltv = 1, cash = 0),
    max_price(10000, i = 0.10, ltv = 1)
  )
})

test_that("rates close to zero give the same result as zero", {
  for (m in c("sac", "price", "mixed")) {
    for (i in c(1e-15, 1e-13, 1e-10)) {
      args <- list(i = i, method = m, rate_type = "nominal")
      expect_equal(
        do.call(max_price, c(10000, args, cash = 10000)),
        max_price(10000, i = 0, method = m, cash = 10000)
      )
      s <- do.call(amortization_table, c(500000, args))
      expect_equal(sum(s$principal), 400000)
      expect_equal(s$balance_start - s$principal, s$balance_end)
    }
  }
})

test_that("all the cash goes into the purchase when income is the limit", {
  for (m in c("sac", "price", "mixed")) {
    args <- list(
      i = 0.11,
      method = m,
      mip_rate = 0.0003,
      dfi_rate = 0.00008,
      admin_fee = 25
    )
    price <- do.call(max_price, c(list(12000, cash = 110000), args))
    loan <- do.call(max_loan, c(list(12000, cash = 110000), args))

    expect_equal(price, loan + 110000)
    expect_lt(loan / price, 0.8)
    # The loan uses the whole payment the income allows.
    expect_equal(
      do.call(first_payment, c(list(price, ltv = loan / price), args)),
      0.3 * 12000
    )
  }
})

test_that("more cash never lowers the price", {
  price <- max_price(
    12000,
    i = 0.11,
    cash = seq(0, 1e6, by = 10000),
    dfi_rate = 0.0001
  )
  expect_true(all(diff(price) > 0))
})

test_that("a household can buy outright when income supports no loan", {
  expect_equal(max_price(50, i = 0.1, admin_fee = 25, cash = 300000), 300000)
  expect_equal(max_loan(50, i = 0.1, admin_fee = 25, cash = 300000), 0)
  # The fee takes the whole payment, so the loan is exactly zero.
  expect_identical(max_loan(1000, i = 0, admin_fee = 300, cash = 51000), 0)
})

test_that("cash recycles with income and propagates missing values", {
  expect_equal(
    max_price(10000, i = 0.10, ltv = 0.8, cash = c(50000, 60000)),
    c(250000, 300000)
  )
  expect_equal(
    max_loan(c(10000, 20000), i = 0.10, ltv = 0.8, cash = 50000),
    c(200000, 200000)
  )
  expect_true(is.na(max_price(10000, i = 0.10, ltv = 1, cash = NA)))
  expect_true(is.na(max_loan(NA, i = 0.10, cash = 50000)))
  expect_error(max_price(c(5000, 10000), i = 0.10, cash = 1:3))
})

test_that("max_loan returns the loan, not the price", {
  expect_equal(
    max_loan(10000, i = 0.10, ltv = 0.6),
    max_price(10000, i = 0.10, ltv = 0.6) * 0.6
  )
})

test_that("SAC is the most demanding at the first payment", {
  args <- list(price = 500000, i = 0.10, ltv = 0.7)
  sac <- do.call(min_income, c(args, method = "sac"))
  price <- do.call(min_income, c(args, method = "price"))
  mixed <- do.call(min_income, c(args, method = "mixed"))
  expect_gt(sac, mixed)
  expect_gt(mixed, price)
})

test_that("functions are vectorized and recycle every argument", {
  out <- max_price(c(3000, 6000, 12000), i = c(0.05, 0.07, 0.10))
  expect_length(out, 3)
  expect_true(all(diff(out) > 0))
  expect_length(min_income(c(2e5, 3e5), i = 0.1, ltv = c(0.8, 0.7)), 2)
  expect_error(min_income(c(2e5, 3e5, 4e5), i = c(0.1, 0.2)))
  expect_error(min_income(c(2e5, 3e5), i = 0.1, pti = c(0.3, 0.3, 0.3)))
})

test_that("NA inputs propagate instead of erroring", {
  out <- max_price(c(5000, NA), i = 0.1)
  expect_true(is.na(out[2]))
  expect_false(is.na(out[1]))
  expect_true(is.na(max_price(5000, i = NA)))
})

test_that("invalid terms and shares are rejected", {
  expect_error(first_payment(3e5, i = 0.1, n = Inf), "whole number")
  expect_error(first_payment(3e5, i = 0.1, n = 0), "whole number")
  expect_error(loan_summary(3e5, i = 0.1, pti = 0), "pti")
  expect_error(loan_summary(3e5, i = 0.1, pti = 2), "pti")
  expect_error(min_income(Inf, i = 0.1), "price")
  expect_error(max_price(10000, i = Inf), "rate")
  expect_error(max_price(10000, i = 0.1, admin_fee = Inf), "admin_fee")
  expect_error(max_price(10000, i = 0.1, cash = Inf), "cash")
})

test_that("loan_summary is internally consistent", {
  s <- loan_summary(c(300000, 500000), i = 0.10, pti = 0.3, admin_fee = 25)
  expect_s3_class(s, "tbl_df")
  expect_named(
    s,
    c(
      "price",
      "down_payment",
      "loan",
      "charges",
      "first_payment",
      "min_income",
      "rate_monthly",
      "n",
      "method"
    )
  )
  expect_equal(s$n, c(360, 360))
  expect_equal(s$rate_monthly, rep(annual_to_monthly(0.10), 2))
  expect_equal(s$down_payment + s$loan, s$price)
  expect_equal(s$min_income * 0.3, s$first_payment)
  expect_equal(s$first_payment, first_payment(s$price, i = 0.1, admin_fee = 25))
  expect_equal(s$charges, c(25, 25))
})

test_that("loan_summary charges are exactly zero without insurance or fees", {
  for (m in c("sac", "price", "mixed")) {
    s <- loan_summary(c(3e5, 5e5, 8e5), i = 0.11, method = m)
    expect_identical(s$charges, c(0, 0, 0))
  }
})

test_that("matrices are rejected, one-dimensional arrays are accepted", {
  incomes <- matrix(c(10000, 12000), nrow = 1)
  expect_error(max_loan(incomes, i = 0.1, ltv = c(0.7, 0.8)), "income")
  expect_error(loan_summary(5e5, i = matrix(0.1)), "`i` must be a vector")

  medians <- tapply(c(5e5, 3e5, 4e5), c("a", "b", "b"), median)
  expect_equal(
    as.numeric(min_income(medians, i = 0.1)),
    min_income(c(5e5, 3.5e5), i = 0.1)
  )
})
