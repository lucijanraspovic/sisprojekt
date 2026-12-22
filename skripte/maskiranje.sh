#!/bin/bash
mysql -e "CREATE DATABASE firma_test"
mysql firma_test < /srv/test-okolina/var/backups/mysql/firma.sql
echo "PRIJE maskiranja:"
mysql -t firma_test -e "SELECT * FROM zaposlenici"
mysql firma_test -e "UPDATE zaposlenici SET ime=CONCAT('Zaposlenik',id), prezime='Test', placa=ROUND(1000+RAND()*2000,2)"
mysql firma_test -e "UPDATE narudzbe SET kupac=CONCAT('Kupac-',LPAD(id,3,'0'))"
echo "POSLIJE maskiranja:"
mysql -t firma_test -e "SELECT * FROM zaposlenici"
mysql -t firma_test -e "SELECT * FROM narudzbe"
shred -u /srv/test-okolina/var/backups/mysql/firma.sql
echo "dump firma.sql obrisan (shred)"
