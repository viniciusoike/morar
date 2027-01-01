# Classify price-to-income ratios

Uses the categories of the Demographia International Housing
Affordability report since its 2024 edition. Ratios are rounded to one
decimal first, as in the report.

## Usage

``` r
pir_category(pir)
```

## Arguments

- pir:

  Numeric vector of price-to-income ratios, as returned by
  [`calc_pir()`](https://viniciusoike.github.io/morar/reference/calc_pir.md).

## Value

An ordered factor.

## Details

|               |                         |
|---------------|-------------------------|
| Ratio         | Category                |
| 3.0 and under | Affordable              |
| 3.1 to 4.0    | Moderately unaffordable |
| 4.1 to 5.0    | Seriously unaffordable  |
| 5.1 to 8.9    | Severely unaffordable   |
| 9.0 and over  | Impossibly unaffordable |

## Examples

``` r
pir_category(c(2.5, 3.5, 4.5, 8, 12))
#> [1] Affordable              Moderately unaffordable Seriously unaffordable 
#> [4] Severely unaffordable   Impossibly unaffordable
#> 5 Levels: Affordable < Moderately unaffordable < ... < Impossibly unaffordable
```
