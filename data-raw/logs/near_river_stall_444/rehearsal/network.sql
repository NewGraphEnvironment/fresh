-- a made-up group: a 1,000 segment river and 999 tributaries of 15 segments, 100 m each
create table whse_basemapping.fwa_stream_networks_sp as
with s as (
 select 1 blk, g drm_i, 0 k, '100'::ltree ws, ('100.'||lpad((g*900)::text,6,'0'))::ltree lc, g*100.0 x0, 0.0 y0, 1250 edge, 7 ord from generate_series(0,999) g
 union all
 select 1000+k, g, k, ('100.'||lpad((k*900-450)::text,6,'0'))::ltree, ('100.'||lpad((k*900-450)::text,6,'0')||'.'||lpad((g*60000+1)::text,6,'0'))::ltree, k*100.0-50, g*100.0, 1000, 1 from generate_series(1,999) k, generate_series(0,14) g)
select row_number() over ()::bigint linear_feature_id, 'SYNT'::varchar(4) watershed_group_code, blk blue_line_key, blk watershed_key,
 drm_i*100.0::float8 downstream_route_measure, (drm_i+1)*100.0::float8 upstream_route_measure, 100.0::float8 length_metre, 0.01::float8 gradient,
 edge edge_type, null::int waterbody_key, ord stream_order, ws wscode_ltree, lc localcode_ltree, repeat('x',500) filler,
 st_setsrid(st_makeline(st_makepoint(x0,y0), case when k=0 then st_makepoint(x0+100,0) else st_makepoint(x0,y0+100) end),3005)::geometry(LineString,3005) geom from s;
alter table whse_basemapping.fwa_stream_networks_sp add primary key (linear_feature_id);
create table whse_basemapping.fwa_stream_networks_channel_width as select linear_feature_id, case when blue_line_key=1 then 30.0 else 2.0 end::float8 channel_width from whse_basemapping.fwa_stream_networks_sp;
create table whse_basemapping.fwa_stream_networks_discharge as select linear_feature_id, case when blue_line_key=1 then 5.0 else 0.2 end::float8 mad_m3s from whse_basemapping.fwa_stream_networks_sp;
analyze;
