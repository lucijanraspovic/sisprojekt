#!/bin/bash
echo "--- master kljuc ---"
scp sisprojektlucijan@backup-server:prijenos-kljuca/master.pem /etc/bacula/master.pem
ssh sisprojektlucijan@backup-server "shred -u prijenos-kljuca/master.pem"
chmod 600 /etc/bacula/master.pem
ls -l /etc/bacula/master.pem
grep -q "PKI Keypair" /etc/bacula/bacula-fd.conf || sed -i '/^FileDaemon *{/a\  PKI Signatures = Yes\n  PKI Encryption = Yes\n  PKI Keypair = "/etc/bacula/master.pem"' /etc/bacula/bacula-fd.conf
grep PKI /etc/bacula/bacula-fd.conf
bacula-fd -t -c /etc/bacula/bacula-fd.conf && systemctl restart bacula-fd
systemctl is-active bacula-fd

echo "--- brisemo staru testnu okolinu ---"
rm -rf /srv/test-okolina /srv/tls-test /srv/bez-kljuca /srv/kopija-dup /srv/test-duplicity
mysql -e "DROP DATABASE IF EXISTS firma_test"
ls /srv

echo "--- postfix i automatski test oporavka ---"
echo "postfix postfix/main_mailer_type select Local only" | debconf-set-selections
echo "postfix postfix/mailname string test-server" | debconf-set-selections
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y -qq postfix mailutils > /dev/null
systemctl is-active postfix
cp /mnt/test-oporavka.py /usr/local/bin/test-oporavka.py
chmod 755 /usr/local/bin/test-oporavka.py
echo "0 4 * * 0 root /usr/bin/python3 /usr/local/bin/test-oporavka.py > /dev/null 2>&1" > /etc/cron.d/test-oporavka
cat /etc/cron.d/test-oporavka
