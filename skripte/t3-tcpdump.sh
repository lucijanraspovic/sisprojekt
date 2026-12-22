#!/bin/bash
timeout 120 tcpdump -i enp0s9 -w /tmp/bacula.pcap "port 9102 or port 9103" 2> /dev/null &
echo "snimam promet... pokreni restore na backup-serveru pa stisni Enter"
read x
sleep 2; pkill tcpdump; sleep 1
echo "paketa: $(tcpdump -r /tmp/bacula.pcap 2> /dev/null | wc -l)"
echo "citljiv tekst u prometu:"
tcpdump -r /tmp/bacula.pcap -A 2> /dev/null | grep -o "Hello.*" | head -3
echo "koliko puta se vidi tekst iz dokumenata: $(strings /tmp/bacula.pcap | grep -c -i -E 'UGOVOR|Interni dokument')"
