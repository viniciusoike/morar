# Default loan-to-value ratio by amortization method

Caixa SBPE convention checked in September 2026: 80% for SAC and 70% for
Price. The mixed method uses the Price limit. Pass `ltv` explicitly for
another product or lender.

## Usage

``` r
default_ltv(method = c("sac", "price", "mixed"))
```

## Arguments

- method:

  Amortization method: `"sac"` (constant amortization, default),
  `"price"` (constant payment) or `"mixed"` (average of SAC and Price
  payments, the *Sistema de Amortização Misto*).

## Value

A number in (0, 1\].

## Examples

``` r
default_ltv("sac")
#> [1] 0.8
default_ltv("price")
#> [1] 0.7
```
