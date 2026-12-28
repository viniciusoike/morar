# How much home can a household afford?

A household earns R\$ 12,000 a month and has saved R\$ 110,000. It wants
to buy an apartment that costs R\$ 500,000, and a bank offers a 30-year
mortgage at 11% a year. Can it afford the apartment?

``` r

library(morar)

price <- 500000
income <- 12000
savings <- 110000
rate <- 0.11
```

It cannot on these terms. If the bank finances 80% of the price, the
apartment requires a monthly income of about R\$ 15,350, and this
household can afford a price of about R\$ 390,884. Putting all its
savings into the down payment raises that price to about R\$ 422,707.
The sections below derive these numbers and show how they change with
the type of mortgage and the interest rate.

All prices, incomes, savings, rates and fees in this vignette are
illustrative. They are not market data or quotes from a lender.

## The income an apartment requires

[`min_income()`](https://viniciusoike.github.io/morar/reference/min_income.md)
returns the monthly income needed to finance a property.

``` r

min_income(price, i = rate)
#> [1] 15349.83
```

This number depends on three default terms.

- The loan-to-value ratio (LTV) is the share of the price that the bank
  finances. Here it is 80%, so the household borrows R\$ 400,000 and
  pays R\$ 100,000 up front.
- The payment-to-income ratio (`pti`) is the largest share of income
  that the first payment may take. It is 30%.
- The term (`n`) is 360 months.

The loan also follows SAC (*Sistema de Amortização Constante*), a common
mortgage type in Brazil and the default `method`. Under SAC the borrower
repays the same amount of principal every month and pays interest on the
remaining balance. The first payment is therefore the largest one, and
it determines the income requirement.

The calculation is short enough to do by hand. The first payment adds
one month of principal to one month of interest on the full loan.

``` r

loan <- 0.8 * price
rate_monthly <- (1 + rate)^(1 / 12) - 1

first <- loan / 360 + loan * rate_monthly
first
#> [1] 4604.949
first / 0.3
#> [1] 15349.83
```

The monthly rate compounds to 11% over a year, which makes 11% an
*effective* annual rate. Brazilian lenders also quote *nominal* rates,
which are 12 times the monthly rate. Pass `rate_type = "nominal"` for
those.

### Insurance and fees

Brazilian mortgage payments also include two insurance premiums and an
administrative fee. MIP (*Morte e Invalidez Permanente*) covers the
borrower’s death or permanent disability and is charged on the
outstanding balance. DFI (*Danos Físicos ao Imóvel*) covers damage to
the property. Insurers charge it on the appraised value, and morar uses
the price as an approximation. These charges vary by lender, and MIP
rates also depend on the borrower’s age, so all three default to zero.

``` r

min_income(
  price,
  i = rate,
  mip_rate = 0.0003,
  dfi_rate = 0.00008,
  admin_fee = 25
)
#> [1] 15966.5
```

These charges add R\$ 185 to the first payment and R\$ 617 to the
required income. The remaining examples leave them out.

## SAC and Price compared

The main alternative to SAC is the Price system, the standard annuity
loan. Its monthly payment stays constant. Early payments are mostly
interest, and the share of principal grows over time.

The two systems have different default LTVs in morar:
[`default_ltv()`](https://viniciusoike.github.io/morar/reference/default_ltv.md)
returns 80% for SAC and 70% for Price. These values follow the
convention of Caixa, a state-owned bank, for loans funded by savings
deposits (SBPE), as checked in September 2026. To compare the systems
themselves, give both the same LTV.

``` r

min_income(price, i = rate, ltv = 0.7, method = "sac")
#> [1] 13431.1
min_income(price, i = rate, ltv = 0.7, method = "price")
#> [1] 10655.84

sched_sac <- amortization_table(price, i = rate, ltv = 0.7, method = "sac")
sched_price <- amortization_table(price, i = rate, ltv = 0.7, method = "price")
```

Price requires less income because its first payment is R\$ 3,197,
against R\$ 4,029 under SAC. The SAC payment then falls every month, and
from month 100 it is below the Price payment.

``` r

library(ggplot2)

payments <- data.frame(
  system = rep(c("SAC", "Price"), each = 360),
  month = c(sched_sac$period, sched_price$period),
  payment = c(sched_sac$payment, sched_price$payment)
)
line_labels <- data.frame(
  system = c("SAC", "Price"),
  month = c(240, 240),
  payment = c(2350, 3450)
)

ggplot(payments, aes(month, payment, color = system)) +
  geom_line(linewidth = 1) +
  geom_text(data = line_labels, aes(label = system), fontface = "bold") +
  scale_x_continuous(breaks = seq(0, 360, by = 60)) +
  scale_y_continuous(
    limits = c(0, 4500),
    breaks = seq(0, 4000, by = 1000),
    labels = function(x) format(x, big.mark = ","),
    expand = expansion(mult = c(0, 0.02))
  ) +
  scale_color_manual(values = c(SAC = "#1E3A5F", Price = "#B85C14")) +
  labs(
    title = "SAC payments fall below Price payments from month 100",
    x = "Month",
    y = "Monthly payment (R$)"
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "none",
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    plot.title.position = "plot"
  )
```

![Line chart of monthly payments over 360 months for a R\$ 350,000 loan
at 11% a year. The SAC payment falls in a straight line from about R\$
4,000 to about R\$ 1,000. The Price payment is constant at about R\$
3,200. The lines cross at month
100.](morar_files/figure-html/payments-plot-1.png)

Total interest is higher under Price.

``` r

sum(sched_sac$interest)
#> [1] 551808
sum(sched_price$interest)
#> [1] 800830.3
```

This gap does not mean that Price charges a higher rate. Both loans cost
11% a year, and both payment streams are worth R\$ 350,000 today when
discounted at that rate. Price borrowers pay more interest because they
repay principal more slowly and so owe more for longer.

## The price an income can support

[`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md)
answers the inverse question. Its `cash` argument caps the price at what
the down payment allows, and the lower of the income and cash limits
applies.

``` r

# Income limit alone
max_price(income, i = rate)
#> [1] 390883.8

# Income and cash limits together
max_price(income, i = rate, cash = savings)
#> [1] 390883.8
```

The two results are equal, so income is what limits this household under
SAC. Its savings would cover a 20% down payment on a property of up to
R\$ 550,000.

Price reverses the situation.

``` r

max_price(income, i = rate, method = "price")
#> [1] 563071.7
max_price(income, i = rate, method = "price", cash = savings)
#> [1] 366666.7
```

The lower first payment raises the income limit above R\$ 500,000, but a
70% LTV requires a 30% down payment. The savings support a price of only
R\$ 366,667, which is less than under SAC.

[`max_price()`](https://viniciusoike.github.io/morar/reference/max_price.md)
keeps the LTV fixed, so it does not put leftover savings toward a larger
down payment. In the SAC example the household spends R\$ 78,177 of its
R\$ 110,000. To use all of it, add the savings to the largest loan that
the income supports.

``` r

largest_loan <- max_loan(income, i = rate)
largest_loan + savings
#> [1] 422707.1

# Implied LTV
largest_loan / (largest_loan + savings)
#> [1] 0.7397725
```

The affordable price rises to about R\$ 422,707, still short of R\$
500,000. This shortcut is valid under two conditions. The implied LTV
must not exceed the lender’s limit, and here it is below 80%. `dfi_rate`
must also be zero, because DFI depends on the price and not on the loan.

## The effect of the interest rate

The affordability functions are vectorized, so one call covers several
rates.

``` r

rates <- c(0.08, 0.10, 0.12, 0.14)

by_rate <- data.frame(
  rate = 100 * rates,
  min_income = min_income(price, i = rates),
  max_price = max_price(income, i = rates),
  hai = calc_hai(price, income, i = rates)
)

knitr::kable(
  by_rate,
  digits = c(0, 0, 0, 1),
  col.names = c(
    "Rate (% a year)",
    "Income needed (R$)",
    "Highest price (R$)",
    "HAI"
  ),
  format.args = list(big.mark = ",")
)
```

| Rate (% a year) | Income needed (R$`)| Highest price (R`$) |     HAI |      |
|----------------:|-----------------------------------------:|--------:|-----:|
|               8 |                                   12,282 | 488,503 | 97.7 |
|              10 |                                   14,336 | 418,530 | 83.7 |
|              12 |                                   16,355 | 366,851 | 73.4 |
|              14 |                                   18,342 | 327,115 | 65.4 |

The second column is the income needed for the R\$ 500,000 apartment,
and the third is the highest price that R\$ 12,000 a month can support.
Both keep the LTV at 80%. When the rate goes from 8% to 14%, the
required income rises by 49% and the highest price falls by 33%. The
payment rises less than the rate does because the principal part of a
SAC payment does not depend on interest.

At 8% and an 80% LTV, the household falls just short of the apartment.
Its full savings close the gap.

``` r

loan_at_8 <- max_loan(income, i = 0.08)
loan_at_8 + savings
#> [1] 500802.8

# Implied LTV
loan_at_8 / (loan_at_8 + savings)
#> [1] 0.7803527
```

At 8%, a down payment of R\$ 110,000 brings the LTV to 78%, and the
household meets both the income and the down payment requirements.

## Affordability indices

The last column of the table is the Housing Affordability Index (HAI),
which divides household income by the income required and multiplies the
result by 100. At an HAI of 100, income is exactly what the first
payment requires. The index does not check whether the household can
afford the down payment.

``` r

calc_hai(price, income, i = rate)
#> [1] 78.17677
```

At 11%, the household has 78% of the income it needs for a loan at 80%
LTV.

The price-to-income ratio (PIR) divides the price by annual income. It
ignores credit conditions, so it stays the same at every interest rate.

``` r

pir <- calc_pir(price, income)
pir
#> [1] 3.472222
pir_category(pir)
#> [1] Moderately unaffordable
#> 4 Levels: Affordable < Moderately unaffordable < ... < Severely unaffordable
```

The apartment costs about 3.5 years of income. The category uses cutoffs
of 3, 4 and 5 from the Demographia International Housing Affordability
report. The report applies them to the median price and median income of
a whole market, so read the label for a single household as a rough
reference. Its 2024 edition also separates ratios of 9 or more, which
[`pir_category()`](https://viniciusoike.github.io/morar/reference/pir_category.md)
includes in “Severely unaffordable”.

Both indices accept vectors, so they also work with median prices and
incomes by city or by year.

## What the model leaves out

morar gives an estimate of affordability under simple assumptions.

- It does not determine bank approval. Banks also consider credit
  history, other debts, age and proof of income.
- It compares income with the first payment only and does not follow
  income over the life of the loan.
- It uses a fixed interest rate and does not index the outstanding
  balance. Many Brazilian mortgages adjust the balance by the TR, a
  reference rate, or by the IPCA, the consumer price index. At the same
  contract rate, a positive index makes later payments higher than the
  ones shown here.
- It counts only the down payment as an upfront cost. Transfer tax,
  registration and other purchase costs need separate savings.
- Its default LTVs are a dated convention. Pass `ltv`, `pti` and `n` to
  match the terms of a specific lender.

See
[`?min_income`](https://viniciusoike.github.io/morar/reference/min_income.md)
and
[`?max_price`](https://viniciusoike.github.io/morar/reference/max_price.md)
for all arguments, and
[`loan_summary()`](https://viniciusoike.github.io/morar/reference/loan_summary.md)
for a table with every component of one or more loans.
