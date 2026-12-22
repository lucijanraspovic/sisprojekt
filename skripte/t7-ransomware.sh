#!/bin/bash
T=/srv/test-okolina/srv/firma/dokumenti
sha256sum $T/* > /root/prije.sha
K=$(openssl rand -hex 16)
for f in $T/*.txt; do openssl enc -aes-256-cbc -pbkdf2 -k $K -in $f -out $f.locked && rm $f; done
echo "Platite 1 BTC" > $T/PROCITAJ.txt
ls $T | head -5
echo "ispravnih datoteka: $(sha256sum -c /root/prije.sha 2> /dev/null | grep -c ': OK') od $(wc -l < /root/prije.sha)"
rm -rf $T
export PASSPHRASE=$(cat /root/.backup-gpg-pass)
time duplicity restore --path-to-restore srv/firma/dokumenti sftp://sisprojektlucijan@backup-server//srv/backups/duplicity/firma $T
echo "ispravnih nakon povrata: $(sha256sum -c /root/prije.sha 2> /dev/null | grep -c ': OK') od $(wc -l < /root/prije.sha)"
