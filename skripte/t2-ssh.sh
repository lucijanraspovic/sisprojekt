#!/bin/bash
for h in client backup-server; do
  echo "$h:"
  ssh -o BatchMode=yes -o PubkeyAuthentication=no -o StrictHostKeyChecking=no nobody@$h true
done
