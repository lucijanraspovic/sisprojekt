#!/bin/bash
echo "postfix postfix/main_mailer_type select Local only" | debconf-set-selections
echo "postfix postfix/mailname string client" | debconf-set-selections
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postfix mailutils > /dev/null
systemctl is-active postfix
cp /mnt/backup-provjera.py /usr/local/bin/backup-provjera.py
chmod 755 /usr/local/bin/backup-provjera.py
rm -f /etc/cron.d/duplicity-firma
echo "0 2 * * * root /usr/bin/python3 /usr/local/bin/backup-provjera.py > /dev/null 2>&1" > /etc/cron.d/backup-provjera
cat /etc/cron.d/backup-provjera
