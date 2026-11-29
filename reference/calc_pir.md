# Price-to-income ratio (PIR)

Property price divided by **annual** household income.

## Usage

``` r
calc_pir(price, income, annual_factor = 12)
```

## Arguments

- price:

  Property price. Vectorized.

- income:

  Monthly household income. Vectorized.

- annual_factor:

  Number of monthly incomes in a year. Default `12`. Use `40 / 3` (about
  13.33) to include the 13th salary and the vacation bonus of formal
  Brazilian workers.

## Value

Numeric vector.

## See also

[`pir_category()`](https://viniciusoike.github.io/morar/reference/pir_category.md)

## Examples

``` r
calc_pir(price = 500000, income = 10000)
#> [1] 4.166667
calc_pir(price = 500000, income = 10000, annual_factor = 40 / 3)
#> [1] 3.75
```
