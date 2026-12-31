-- whse_basemapping.fwa_downstream(), its 4, 10, 11-argument forms
-- read from PostgreSQL 17.5 (Debian 17.5-1.pgdg110+1), PostGIS 3.5.2
CREATE OR REPLACE FUNCTION whse_basemapping.fwa_downstream(wscode_ltree_a ltree, localcode_ltree_a ltree, wscode_ltree_b ltree, localcode_ltree_b ltree)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$


SELECT
-- watershed code a is a descendant of watershed code b
  wscode_ltree_a <@ wscode_ltree_b AND
  (
    -- AND localcode of a is bigger than localcode of b at given level
    subltree(
        localcode_ltree_a,
        0,
        nlevel(localcode_ltree_b)
    ) > localcode_ltree_b
    -- OR, where b's wscode and localcode are equivalent
    -- (ie, at bottom segment of a given watershed code)
    -- but excluding records in a and b on same stream
    OR (
        wscode_ltree_b = localcode_ltree_b AND
        wscode_ltree_a != wscode_ltree_b
    )
  )

$function$

CREATE OR REPLACE FUNCTION whse_basemapping.fwa_downstream(blue_line_key_a integer, downstream_route_measure_a double precision, wscode_ltree_a ltree, localcode_ltree_a ltree, blue_line_key_b integer, downstream_route_measure_b double precision, wscode_ltree_b ltree, localcode_ltree_b ltree, include_equivalents boolean DEFAULT false, tolerance double precision DEFAULT 0.001)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$

SELECT
  whse_basemapping.FWA_Downstream(
    blue_line_key_a,
    downstream_route_measure_a,
    downstream_route_measure_a,
    wscode_ltree_a,
    localcode_ltree_a,
    blue_line_key_b,
    downstream_route_measure_b,
    wscode_ltree_b,
    localcode_ltree_b,
    include_equivalents,
    tolerance
  )

$function$

CREATE OR REPLACE FUNCTION whse_basemapping.fwa_downstream(blue_line_key_a integer, downstream_route_measure_a double precision, upstream_route_measure_a double precision, wscode_ltree_a ltree, localcode_ltree_a ltree, blue_line_key_b integer, downstream_route_measure_b double precision, wscode_ltree_b ltree, localcode_ltree_b ltree, include_equivalents boolean DEFAULT false, tolerance double precision DEFAULT 0.001)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$

  SELECT

    CASE WHEN include_equivalents IS False THEN
    -- criteria 1 - on the same stream and lower down (minus tolerance/fudge factor)
    -- the tolerance value nudges record a down slightly so that equivalent/near equivalent features are not returned
        (
            blue_line_key_a = blue_line_key_b AND
            downstream_route_measure_b <= downstream_route_measure_a - tolerance

        )
    OR
    -- criteria 2 - watershed code a is a descendant of watershed code b
        (
            wscode_ltree_a <@ wscode_ltree_b AND
            (
                -- AND localcode of a is bigger than localcode of b at given level
                subltree(
                    localcode_ltree_a,
                    0,
                    nlevel(localcode_ltree_b)
                ) > localcode_ltree_b
                -- OR, where b's wscode and localcode are equivalent
                -- (ie, at bottom segment of a given watershed code)
                -- but excluding records in a and b on same stream
                OR (
                    wscode_ltree_b = localcode_ltree_b AND
                    wscode_ltree_a != wscode_ltree_b
                )
                -- OR any missed side channels on the same watershed code
                OR (
                    wscode_ltree_a = wscode_ltree_b AND
                    blue_line_key_a != blue_line_key_b
                  AND localcode_ltree_a > localcode_ltree_b)
                )
        )

  ELSE

    -- criteria 1 - on the same stream and lower down or in the same position
    -- the tolerance value is how far the features can be apart to be considered at the same spot
    (
      blue_line_key_a = blue_line_key_b AND
      (
        downstream_route_measure_b < downstream_route_measure_a  OR
        abs(downstream_route_measure_a - downstream_route_measure_b) <= tolerance
      )
    )

    OR
    -- criteria 2 - watershed code a is a descendant of watershed code b
        (
            wscode_ltree_a <@ wscode_ltree_b AND
            (
                -- AND localcode of a is bigger than localcode of b at given level
                subltree(
                    localcode_ltree_a,
                    0,
                    nlevel(localcode_ltree_b)
                ) > localcode_ltree_b
                -- OR, where b's wscode and localcode are equivalent
                -- (ie, at bottom segment of a given watershed code)
                -- but excluding records in a and b on same stream
                OR (
                    wscode_ltree_b = localcode_ltree_b AND
                    wscode_ltree_a != wscode_ltree_b
                )
                -- OR any missed side channels on the same watershed code
                OR (
                    wscode_ltree_a = wscode_ltree_b AND
                    blue_line_key_a != blue_line_key_b
                  AND localcode_ltree_a > localcode_ltree_b)
                )
        )

END

$function$

