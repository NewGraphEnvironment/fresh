S=$1; run(){ R_LIBS=$S/lib_$1 timeout 2400 Rscript $S/build.R ${1:0:1} $2 default $S/link > $S/b/$1_$2.log 2>&1; echo "$(date -u +%T) $1 $2 exit $?" >> $S/b/status; }
: > $S/b/status
for pair in "UFRA TATR" "ATNA GLAR"; do for g in $pair; do run before $g & run after $g & done; wait; done; cat $S/b/status; ! grep -v 'exit 0' $S/b/status
