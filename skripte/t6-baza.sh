#!/bin/bash
echo "zaposlenika prije: $(mysql -N -e 'SELECT COUNT(*) FROM firma_test.zaposlenici')"
mysql -e "DROP DATABASE firma_test"
mysql -e "SHOW DATABASES"
time bash /mnt/maskiranje.sh > /dev/null
echo "zaposlenika poslije: $(mysql -N -e 'SELECT COUNT(*) FROM firma_test.zaposlenici')"
