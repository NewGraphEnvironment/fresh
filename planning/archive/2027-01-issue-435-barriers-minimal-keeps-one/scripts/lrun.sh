S=SCRATCH; O=$S/lout; mkdir -p $O
for side in before after; do
  echo "$(date -u +%T) $side start" >> $O/status; pids=""
  for i in 0 1 2 3 4; do
    t=$S/lk_${side}_$i; [ -d $t ] || /bin/cp -c -R $S/link $t
    R_LIBS=$S/lib_$side timeout 2400 Rscript $S/lsuite_pg.R $side $i 5 $t $O > $O/${side}_$i.out 2> $O/${side}_$i.err & pids="$pids $!"
  done
  for p in $pids; do wait $p; echo "$(date -u +%T) $side pid $p exit $?" >> $O/status; done
done
echo "$(date -u +%T) ALLDONE" >> $O/status
