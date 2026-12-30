#!/bin/bash
TODAY=$(date +%F)
LOG="logs/run_$TODAY.log"

mkdir -p input result trash errors logs archive
[ -s result/report.csv ] || echo "id,date,city,sum" > result/report.csv

log() {
    echo "$1" | tee -a "$LOG"
}

log "[$(date +%H:%M)] INFO: job started"

for file in upcoming-sample-data/*; do
    [ -f "$file" ] || continue
    mv "$file" input/
done

for file in input/*.tmp; do
	[ -e "$file" ] || continue
	mv "$file" trash/
	log "[$(date +%H:%M)] INFO: moved $(basename "$file") to trash/"
done

process_file() {
    local file=$1
    local name=$(basename "$file" .csv)
	local archived_file="archive/${name}_${TODAY}.csv"

	if [ -e "$archived_file" ]; then
		log "[$(date +%H:%M)] WARNING: duplicate file $name"
		mv "$file" errors/
		return
	fi

    log "[$(date +%H:%M)] INFO: reading input/$name"

    if head -n 1 "$file" | grep -q "unit_price"; then
	    local city sum
	    
	    city=$(awk -F',' 'NR==2 {print $5}' "$file")
	    sum=$(awk -F',' 'NR>1 {total += $3*$4} END {printf "%.2f", total}' "$file")
	    ID=$(awk -F',' 'NR>1 && $1>max {max=$1} END {print max+0}' result/report.csv)

	    echo "$ID,$TODAY,$city,$sum" >> result/report.csv

	    mv "$file" "archive/${name}_${TODAY}.csv"

	    log "[$(date +%H:%M)] INFO: sales sum of $city is $sum"
	    log "[$(date +%H:%M)] INFO: archived as '$name'_'$TODAY'.csv"
    else
	    mv "$file" errors/
	    log "[$(date +%H:%M)] ERROR: missing column 'unit_price' in $name"
    fi

}

for file in input/*.csv; do
	[ -e "$file" ] || continue
	process_file "$file"
done

log "[$(date +%H:%M)] INFO: job finished"

