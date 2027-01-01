# Caixa loan-to-value limit by amortization method

Caixa SBPE convention checked in September 2026: 80% for SAC and 70% for
Price. The mixed method uses the Price limit. The other functions do not
apply these limits on their own; pass the result as `ltv` to use them.

## Usage

``` r
caixa_ltv(method = "sac")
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
caixa_ltv("sac")
#> [1] 0.8
min_income(500000, i = 0.10, ltv = caixa_ltv("price"), method = "price")
#> [1] 9868.726
```
