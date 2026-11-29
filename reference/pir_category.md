# Classify price-to-income ratios

Uses the Demographia International Housing Affordability thresholds: up
to 3 "Affordable", 3-4 "Moderately unaffordable", 4-5 "Seriously
unaffordable", above 5 "Severely unaffordable".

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

## Examples

``` r
pir_category(c(2.5, 3.5, 4.5, 8))
#> [1] Affordable              Moderately unaffordable Seriously unaffordable 
#> [4] Severely unaffordable  
#> 4 Levels: Affordable < Moderately unaffordable < ... < Severely unaffordable
```
