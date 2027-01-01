test_that("schedules fully repay the loan for every method", {
  for (m in c("sac", "price", "mixed")) {
    s <- amortization_table(500000, i = 0.10, ltv = 0.7, method = m)
    expect_equal(nrow(s), 360)
    expect_equal(sum(s$principal), 350000)
    expect_equal(s$balance_end[360], 0, tolerance = 1e-6)
  }
})

test_that("a schedule has one payment column, with charges included", {
  s <- amortization_table(500000, i = 0.10, mip_rate = 0.0003, admin_fee = 25)
  expect_named(
    s,
    c(
      "period",
      "balance_start",
      "interest",
      "principal",
      "charges",
      "payment",
      "balance_end"
    )
  )
  expect_equal(s$payment, s$interest + s$principal + s$charges)
  expect_equal(attr(s, "loan")$total_paid, sum(s$payment))
})

test_that("schedules repay the loan at very high and zero rates", {
  for (m in c("sac", "price", "mixed")) {
    for (i in c(0, 1, 2, 5)) {
      s <- amortization_table(500000, i = i, n = 420, method = m)
      expect_equal(s$balance_end[420], 0)
      expect_equal(sum(s$principal), 400000)
      expect_equal(s$balance_start - s$principal, s$balance_end)
      expect_equal(
        s$payment[1],
        first_payment(500000, i = i, n = 420, method = m)
      )
    }
  }
})

test_that("SAC has constant principal, Price has constant payment", {
  sac <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "sac")
  price <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "price")
  expect_equal(unique(round(sac$principal, 8)), round(350000 / 360, 8))
  expect_equal(length(unique(round(price$payment, 8))), 1)
})

test_that("first scheduled payment matches first_payment", {
  for (m in c("sac", "price", "mixed")) {
    s <- amortization_table(
      400000,
      i = 0.11,
      n = 420,
      method = m,
      mip_rate = 0.0003,
      dfi_rate = 0.0001,
      admin_fee = 25
    )
    expect_equal(
      s$payment[1],
      first_payment(
        400000,
        i = 0.11,
        n = 420,
        method = m,
        mip_rate = 0.0003,
        dfi_rate = 0.0001,
        admin_fee = 25
      )
    )
  }
})

test_that("MIP falls with the balance, DFI and the fee stay flat", {
  s <- amortization_table(
    500000,
    i = 0.10,
    ltv = 0.8,
    mip_rate = 0.0003,
    dfi_rate = 0.0001,
    admin_fee = 25
  )
  expect_equal(s$charges, 0.0003 * s$balance_start + 0.0001 * 500000 + 25)
  expect_true(all(diff(s$charges) < 0))
  expect_equal(s$payment, s$interest + s$principal + s$charges)
})

test_that("Price pays more total interest than SAC", {
  sac <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "sac")
  price <- amortization_table(500000, i = 0.10, ltv = 0.7, method = "price")
  expect_gt(sum(price$interest), sum(sac$interest))
})

test_that("amortization_table rejects vector inputs", {
  expect_error(amortization_table(c(1e5, 2e5), i = 0.1), "one schedule")
})

test_that("amortization_table rejects missing scalar inputs", {
  expect_error(amortization_table(500000, i = 0.1, n = NA), "missing")
  expect_error(amortization_table(500000, i = NA), "missing")
})

test_that("printing changed amounts does not summarize them as the loan", {
  s <- amortization_table(500000, i = 0.10)
  other <- amortization_table(500000, i = 0.12)
  spliced <- rbind(s[1:180, ], other[181:360, ])
  deflated <- s
  deflated$payment <- s$payment / 1.004^s$period

  expect_no_message(expect_output(print(spliced), "A tibble"))
  expect_no_message(expect_output(print(deflated), "A tibble"))
})

test_that("rounding to cents keeps the loan summary", {
  s <- amortization_table(500000, i = 0.10)
  s$interest <- round(s$interest, 2)
  s$payment <- round(s$payment, 2)
  expect_output(
    expect_message(expect_message(print(s), "360 months"), "total interest")
  )
})

test_that("printing a full schedule shows the loan summary", {
  s <- amortization_table(500000, i = 0.10)
  expect_output(
    expect_message(expect_message(print(s), "360 months"), "total interest"),
    "period"
  )
})

test_that("the loan summary shows payments with charges", {
  s <- amortization_table(120000, i = 0, ltv = 1, n = 120, admin_fee = 25)
  expect_output(
    expect_message(
      expect_message(print(s), "120 months"),
      "First payment R$ 1.025,00 | last R$ 1.025,00",
      fixed = TRUE
    )
  )
})

test_that("printing part of a schedule shows the rows without a summary", {
  s <- amortization_table(500000, i = 0.10)
  partial <- list(
    s[, c("period", "payment")],
    s[, setdiff(names(s), "interest")],
    s[, "interest"],
    head(s, 3),
    s[0, ],
    s[rev(seq_len(nrow(s))), ]
  )
  for (x in partial) {
    expect_no_warning(
      expect_no_message(expect_output(print(x), "A tibble"))
    )
  }
})
