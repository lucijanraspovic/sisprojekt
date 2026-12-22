#!/bin/bash
rm -rf /srv/kopija-dup && mkdir /srv/kopija-dup
scp -q sisprojektlucijan@backup-server:/srv/backups/duplicity/firma/* /srv/kopija-dup/
VOL=$(ls /srv/kopija-dup/duplicity-full.*vol1.difftar.gpg | tail -1)
echo "rijec UGOVOR u kopiji: $(strings $VOL | grep -c UGOVOR) puta"
echo "mijenjam 1 bajt u $VOL"
printf 'X' | dd of=$VOL bs=1 seek=5000 count=1 conv=notrunc 2> /dev/null
export PASSPHRASE=$(cat /root/.backup-gpg-pass)
duplicity verify --path-to-restore srv/firma/ugovori file:///srv/kopija-dup /srv/test-okolina/srv/firma/ugovori 2>&1 | tail -3
echo "izlazni kod: ${PIPESTATUS[0]}"
