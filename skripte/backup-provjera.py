#!/usr/bin/env python3

import hashlib
import json
import logging
import os
import smtplib
import subprocess
import sys
import time
from datetime import datetime
from email.message import EmailMessage

MAPE = ["/srv/firma", "/var/backups/mysql"]
POPISI = "/var/backups/manifest"
SKRIPTA = "/usr/local/sbin/duplicity-backup.sh"
SERVER = "sisprojektlucijan@backup-server:/srv/backups/manifest/"
EMAIL = "root@localhost"

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                    handlers=[logging.FileHandler("/var/log/backup-provjera.log"),
                              logging.StreamHandler()])
log = logging.getLogger()

def sha256(datoteka):
    h = hashlib.sha256()
    with open(datoteka, "rb") as f:
        h.update(f.read())
    return h.hexdigest()

def napravi_popis():
    popis = {}
    for mapa in MAPE:
        for korijen, mape, datoteke in os.walk(mapa):
            for ime in datoteke:
                put = os.path.join(korijen, ime)
                popis[put] = sha256(put)
    return popis

def zadnji_popis():
    datoteke = sorted(d for d in os.listdir(POPISI) if d.startswith("popis-"))
    if not datoteke:
        return None
    with open(os.path.join(POPISI, datoteke[-1])) as f:
        return json.load(f)

def posalji_mail(naslov, tekst):
    poruka = EmailMessage()
    poruka["Subject"] = naslov
    poruka["From"] = "backup@client"
    poruka["To"] = EMAIL
    poruka.set_content(tekst)
    try:
        with smtplib.SMTP("localhost") as s:
            s.send_message(poruka)
        log.info("e-mail poslan: " + naslov)
    except Exception as e:
        log.error("e-mail nije poslan: " + str(e))

os.makedirs(POPISI, exist_ok=True)
log.info("=== pocetak provjere ===")

sada = napravi_popis()
stari = zadnji_popis()
log.info("datoteka: " + str(len(sada)))
if stari:
    nove = [d for d in sada if d not in stari]
    obrisane = [d for d in stari if d not in sada]
    promijenjene = [d for d in sada if d in stari and sada[d] != stari[d]]
    log.info("nove: %d  promijenjene: %d  obrisane: %d" % (len(nove), len(promijenjene), len(obrisane)))
    for d in nove + promijenjene:
        log.info("   " + d)
    if len(promijenjene) > 0.5 * len(stari):
        log.warning("RANSOMWARE ALARM - promijenjeno vise od 50% datoteka, backup se ne radi!")
        posalji_mail("ALARM: moguci ransomware na clientu", "Promijenjeno %d od %d datoteka." % (len(promijenjene), len(stari)))
        sys.exit(1)

po_sazetku = {}
for d, s in sada.items():
    po_sazetku.setdefault(s, []).append(d)
duplikati = [lista for lista in po_sazetku.values() if len(lista) > 1]
for lista in duplikati:
    log.warning("duplikat: " + " = ".join(lista))
log.info("jedinstvenih sadrzaja: %d od %d datoteka" % (len(po_sazetku), len(sada)))
if "--ukloni-duplikate" in sys.argv:
    for lista in duplikati:
        original = sorted(lista)[-1]
        for d in lista:
            if d != original and os.stat(d).st_ino != os.stat(original).st_ino:
                os.remove(d)
                os.link(original, d)
                log.info("duplikat uklonjen: %s -> tvrda veza na %s" % (d, original))

pocetak = time.time()
r = subprocess.run(["bash", SKRIPTA], capture_output=True, text=True)
trajanje = round(time.time() - pocetak, 1)
if r.returncode == 0:
    status = "OK"
    log.info("backup uspjesan, trajanje %s s" % trajanje)
else:
    status = "GRESKA"
    log.error("backup NIJE uspio (kod %d): %s" % (r.returncode, r.stderr[-300:]))

popis = napravi_popis()
ime = os.path.join(POPISI, "popis-" + datetime.now().strftime("%Y%m%d-%H%M%S") + ".json")
with open(ime, "w") as f:
    json.dump(popis, f, indent=1)
log.info("popis spremljen: " + ime)
k = subprocess.run(["scp", "-q", ime, SERVER])
if k.returncode == 0:
    log.info("popis kopiran na backup-server")
else:
    log.error("popis nije kopiran na backup-server")

tekst = "Status: %s\nTrajanje: %s s\nDatoteka: %d\nDuplikata: %d\n" % (status, trajanje, len(popis), len(duplikati))
posalji_mail("Backup client: " + status, tekst)
log.info("=== kraj ===")
