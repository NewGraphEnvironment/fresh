# Write a Number as fresh Writes It into SQL

The text fresh writes a rule's threshold or distance as, in the tables
it fills and in the predicates that read them.
[`frs_near_river()`](https://newgraphenvironment.github.io/fresh/reference/frs_near_river.md)
stores its `threshold` and `distance_max` through it, and a habitat rule
finds its rows by comparing with the same text. Code that selects or
deletes those rows by their numbers has to write them the same way, or a
number with more digits than fresh keeps matches nothing.

## Usage

``` r
frs_sql_num(x)
```

## Arguments

- x:

  A single number, or a list holding one. A missing value and a 64-bit
  integer are refused.

## Value

Character. One SQL literal.

## Details

The number is written with 10 significant digits and a decimal point,
whatever `options(OutDec)` says.

Do not use it for a route measure. A measure is a position, and 10
digits can name a point outside the segment it was read from.

## See also

Other database:
[`frs_db_conn()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_conn.md),
[`frs_db_query()`](https://newgraphenvironment.github.io/fresh/reference/frs_db_query.md),
[`frs_migration_trial()`](https://newgraphenvironment.github.io/fresh/reference/frs_migration_trial.md)

## Examples

``` r
frs_sql_num(0.05)
#> [1] "0.05"
frs_sql_num(Inf)
#> [1] "'Infinity'::double precision"

# 10 significant digits, as a stored threshold is
frs_sql_num(15.0412345678912)
#> [1] "15.04123457"

# Select the rows frs_near_river() wrote for one pair: its measure and
# both numbers, since two measures can share the numbers
sprintf(paste("SELECT * FROM %s WHERE measure = 'discharge'",
  "AND threshold = %s AND distance_max = %s"),
  "fresh.streams_habitat_near_river",
  frs_sql_num(15.0412345678912), frs_sql_num(1000))
#> [1] "SELECT * FROM fresh.streams_habitat_near_river WHERE measure = 'discharge' AND threshold = 15.04123457 AND distance_max = 1000"
```
