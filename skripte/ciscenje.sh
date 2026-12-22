#!/bin/bash
echo "--- prije ciscenja: datoteke s pravim imenom zaposlenika ---"
grep -r -l -a "Horvat" /srv
shred -u /srv/test-okolina/var/backups/mysql/firma.sql
rm -rf /srv/tls-test /srv/kopija-dup /srv/auto-test /srv/test-duplicity
echo "--- poslije ciscenja ---"
grep -r -l -a "Horvat" /srv || echo "nema vise pravih osobnih podataka na test-serveru"
ls /srv
