# Izrada kljuceva za Bacula PKI (client, u /etc/bacula)
openssl genrsa -out client-fd.key 2048
openssl req -new -x509 -key client-fd.key -out client-fd.cert -days 3650 -subj "/CN=client-fd/O=Firma d.o.o."
cat client-fd.key client-fd.cert > client-fd.pem
openssl genrsa -out master.key 2048
openssl req -new -x509 -key master.key -out master.cert -days 3650 -subj "/CN=Bacula master kljuc/O=Firma d.o.o."
cat master.key master.cert > /root/KLJUC-ZA-OPORAVAK/master.pem
shred -u master.key
