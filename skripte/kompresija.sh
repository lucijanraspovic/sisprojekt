#!/bin/bash
echo "--- FileSet ---"
grep -A 12 "Name = \"FirmaFileSet\"" /etc/bacula/bacula-dir.conf
echo "--- kompresija po poslovima ---"
for id in 1 5; do
  echo "JobId $id:"
  echo "list joblog jobid=$id" | bconsole | grep -E "Encryption|Software Compression|SD Bytes Written|FD Bytes Written"
done
