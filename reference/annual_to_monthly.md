# Convert an annual interest rate to a monthly rate

Brazilian lenders quote mortgage rates either as an effective annual
rate (*taxa efetiva*) or as a nominal annual rate (*taxa nominal*, i.e.
12 times the monthly rate). This function converts either form to the
monthly rate used in amortization formulas.

## Usage

``` r
annual_to_monthly(i, rate_type = c("effective", "nominal"))
```

## Arguments

- i:

  Annual interest rate as a decimal (e.g. `0.10` for 10% a.a.).
  Vectorized.

- rate_type:

  Either `"effective"` (default), which compounds: `(1 + i)^(1/12) - 1`,
  or `"nominal"`, which divides: `i / 12`.

## Value

Numeric vector of monthly rates.

## Examples

``` r
annual_to_monthly(0.10)
#> [1] 0.00797414
annual_to_monthly(0.10, rate_type = "nominal")
#> [1] 0.008333333
```
