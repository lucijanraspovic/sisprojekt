#!/bin/bash
export PASSPHRASE=$(cat /root/.backup-gpg-pass)
rm -rf /srv/test-duplicity
time duplicity restore --path-to-restore srv/firma/ugovori sftp://sisprojektlucijan@backup-server//srv/backups/duplicity/firma /srv/test-duplicity
unset PASSPHRASE
cd /srv/test-duplicity && sha256sum * > /tmp/dup.sha
cd /srv/test-okolina/srv/firma/ugovori && sha256sum * > /tmp/bac.sha
cat /tmp/dup.sha
diff /tmp/dup.sha /tmp/bac.sha && echo "ISTO - obje kopije su ispravne"
