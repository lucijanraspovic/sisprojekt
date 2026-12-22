#!/bin/bash
export PASSPHRASE=$(cat /root/.backup-gpg-pass)
duplicity collection-status sftp://sisprojektlucijan@backup-server//srv/backups/duplicity/firma | grep -E "Chain|Full|Incremental|Last full|Total number"
unset PASSPHRASE
