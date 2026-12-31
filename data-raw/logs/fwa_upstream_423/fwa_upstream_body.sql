-- whse_basemapping.fwa_upstream(), its 4, 10, 11-argument forms
-- read from PostgreSQL 17.5 (Debian 17.5-1.pgdg110+1), PostGIS 3.5.2
CREATE OR REPLACE FUNCTION whse_basemapping.fwa_upstream(wscode_ltree_a ltree, localcode_ltree_a ltree, wscode_ltree_b ltree, localcode_ltree_b ltree)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$

SELECT
  -- Simple case, where watershed code and local code of (a) are equivalent.
  -- Return TRUE for all records in (b) that are children of (a)
    (wscode_ltree_a = localcode_ltree_a AND
    wscode_ltree_b <@ wscode_ltree_a AND
    localcode_ltree_b <@ localcode_ltree_a) -- checking local codes is redundant but this ensures invalid local codes are not matched

  -- Where watershed code and local code of (a) are not equivalent and wsc of b is child of wsc a,
  -- more comparison is required - the local codes must be compared.
  OR
    (
      wscode_ltree_a != localcode_ltree_a AND
      wscode_ltree_b <@ wscode_ltree_a AND
      (
       -- tributaries:
       --   - wsc of b is bigger than local code of a - the trib is upstream
       --   - wsc of b is not a child of local code a - exclude trib at the same position
       --   - local code b is child of wsc a (this should be true anyway but a check handles invalid codes)
          (wscode_ltree_b > localcode_ltree_a AND NOT
           wscode_ltree_b <@ localcode_ltree_a AND
           localcode_ltree_b <@ wscode_ltree_a AND
           localcode_ltree_b > localcode_ltree_a
      )
          OR
       -- side channels (higher up on the same stream)
       --
       --   - wsc of b is the same as wsc of a
       --   - local code b is larger than local code of a
          (
            wscode_ltree_b = wscode_ltree_a AND
            localcode_ltree_b >= localcode_ltree_a
          )

      )
  )

$function$

CREATE OR REPLACE FUNCTION whse_basemapping.fwa_upstream(blue_line_key_a integer, downstream_route_measure_a double precision, wscode_ltree_a ltree, localcode_ltree_a ltree, blue_line_key_b integer, downstream_route_measure_b double precision, wscode_ltree_b ltree, localcode_ltree_b ltree, include_equivalents boolean DEFAULT false, tolerance double precision DEFAULT 0.001)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$

SELECT
  whse_basemapping.FWA_Upstream(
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

CREATE OR REPLACE FUNCTION whse_basemapping.fwa_upstream(blue_line_key_a integer, downstream_route_measure_a double precision, upstream_route_measure_a double precision, wscode_ltree_a ltree, localcode_ltree_a ltree, blue_line_key_b integer, downstream_route_measure_b double precision, wscode_ltree_b ltree, localcode_ltree_b ltree, include_equivalents boolean DEFAULT false, tolerance double precision DEFAULT 0.001)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE PARALLEL SAFE
AS $function$


SELECT
  -- b is a child of a, always
  wscode_ltree_b <@ wscode_ltree_a AND

    -- conditional upstream join logic, based on whether watershed codes are equivalent
  (
    CASE
       -- first, consider simple case - streams where wscode and localcode are equivalent
       WHEN include_equivalents IS False AND
          wscode_ltree_a = localcode_ltree_a AND
          (
              -- upstream tribs
              (blue_line_key_b != blue_line_key_a) OR

              -- on same blue line
              (blue_line_key_b = blue_line_key_a AND
               downstream_route_measure_b >= upstream_route_measure_a + tolerance)
          )
          -- exclude distributaries with equivalent codes and different blkeys
          AND NOT (
            wscode_ltree_a = wscode_ltree_b AND
            localcode_ltree_a = localcode_ltree_b AND
            blue_line_key_a != blue_line_key_b
          )
       THEN TRUE

       -- next, the more complicated case - where wscode and localcode are not equal
       WHEN include_equivalents IS False AND
         wscode_ltree_a != localcode_ltree_a AND
          (
                -- on same blue line
              (blue_line_key_b = blue_line_key_a AND
               downstream_route_measure_b >= upstream_route_measure_a + tolerance)
              OR
              -- tributaries: b wscode > a localcode and b wscode is not a child of a localcode
              (wscode_ltree_b > localcode_ltree_a AND
               NOT wscode_ltree_b <@ localcode_ltree_a)
              OR
              -- capture side channels: b is the same watershed code, with larger localcode
              (wscode_ltree_b = wscode_ltree_a
               AND localcode_ltree_b > localcode_ltree_a)
          )
        THEN TRUE

      -- run the same process, but return true for locations at the same measure
      -- (within tolerance)
       WHEN include_equivalents IS True AND
          wscode_ltree_a = localcode_ltree_a AND
          (
              -- upstream tribs
              (blue_line_key_b != blue_line_key_a) OR

              -- on same blue line
              (blue_line_key_b = blue_line_key_a AND
               (downstream_route_measure_b > upstream_route_measure_a OR
                abs(upstream_route_measure_a - downstream_route_measure_b) <= tolerance)
              )
          )
          -- exclude distributaries with equivalent codes and different blkeys
          AND NOT (
            wscode_ltree_a = wscode_ltree_b AND
            localcode_ltree_a = localcode_ltree_b AND
            blue_line_key_a != blue_line_key_b
          )
       THEN TRUE

       -- next, the more complicated case - where wscode and localcode are not equal
       WHEN include_equivalents IS True AND
         wscode_ltree_a != localcode_ltree_a AND
          (
              -- on same blue line
              (blue_line_key_b = blue_line_key_a AND
               (downstream_route_measure_b > upstream_route_measure_a OR
                abs(upstream_route_measure_a - downstream_route_measure_b) <= tolerance)
              )
              OR
              -- tributaries: b wscode > a localcode and b wscode is not a child of a localcode
              (wscode_ltree_b > localcode_ltree_a AND
               NOT wscode_ltree_b <@ localcode_ltree_a)
              OR
              -- capture side channels: b is the same watershed code, with larger localcode
              (wscode_ltree_b = wscode_ltree_a
               AND localcode_ltree_b > localcode_ltree_a)
          )
        THEN TRUE

        ELSE FALSE
    END
  )
$function$

