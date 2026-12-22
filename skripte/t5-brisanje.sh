#!/bin/bash
T=/srv/test-okolina/srv/firma/dokumenti
sha256sum $T/dokument_5.txt
rm $T/dokument_5.txt
echo "u mapi nakon brisanja: $(ls $T | wc -l) datoteka"
export PASSPHRASE=$(cat /root/.backup-gpg-pass)
time duplicity restore --path-to-restore srv/firma/dokumenti/dokument_5.txt sftp://sisprojektlucijan@backup-server//srv/backups/duplicity/firma $T/dokument_5.txt
echo "u mapi nakon povrata: $(ls $T | wc -l) datoteka"
sha256sum $T/dokument_5.txt
