#!/bin/bash
rm -rf /tmp/izvuceno && mkdir /tmp/izvuceno
bextract -V Sifrirano-0001 /srv/backups/bacula /tmp/izvuceno 2>&1 | tail -2
echo "izvucenih datoteka: $(find /tmp/izvuceno -type f | wc -l)"
echo "citljivih redaka s tekstom iz dokumenata: $(grep -r -a -i -c -E 'UGOVOR|Horvat' /tmp/izvuceno | awk -F: '{s+=$NF} END {print s+0}')"
