#!/usr/bin/env python3

import hashlib
import json
import logging
import os
import shutil
import smtplib
import subprocess
import time
from datetime import datetime
from email.message import EmailMessage

CILJ = "sftp://sisprojektlucijan@backup-server//srv/backups/duplicity/firma"
SERVER = "sisprojektlucijan@backup-server"
MAPA = "/srv/auto-test/" + datetime.now().strftime("%Y%m%d-%H%M%S")

logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                    handlers=[logging.FileHandler("/var/log/test-oporavka.log"),
                              logging.StreamHandler()])
log = logging.getLogger()

def sha256(datoteka):
    h = hashlib.sha256()
    with open(datoteka, "rb") as f:
        h.update(f.read())
    return h.hexdigest()

def posalji_mail(naslov, tekst):
    poruka = EmailMessage()
    poruka["Subject"] = naslov
    poruka["From"] = "test-oporavka@test-server"
    poruka["To"] = "root@localhost"
    poruka.set_content(tekst)
    try:
        with smtplib.SMTP("localhost") as s:
            s.send_message(poruka)
        log.info("e-mail poslan: " + naslov)
    except Exception as e:
        log.error("e-mail nije poslan: " + str(e))

log.info("=== automatski test oporavka ===")

os.environ["PASSPHRASE"] = open("/root/.backup-gpg-pass").read().strip()
pocetak = time.time()
r = subprocess.run(["duplicity", "restore", CILJ, MAPA], capture_output=True, text=True)
rto = round(time.time() - pocetak, 2)
del os.environ["PASSPHRASE"]
if r.returncode != 0:
    log.error("restore NIJE uspio: " + r.stderr[-300:])
    posalji_mail("Test oporavka: GRESKA", "Restore nije uspio.\n" + r.stderr[-300:])
    raise SystemExit(1)
log.info("restore gotov u %s s -> %s" % (rto, MAPA))

ime = subprocess.run(["ssh", SERVER, "ls -t /srv/backups/manifest | head -1"],
                     capture_output=True, text=True).stdout.strip()
subprocess.run(["scp", "-q", SERVER + ":/srv/backups/manifest/" + ime, "/tmp/popis.json"])
popis = json.load(open("/tmp/popis.json"))
log.info("popis s clienta: %s (%d datoteka)" % (ime, len(popis)))

ispravne = 0
greske = []
for put, sazetak in popis.items():
    vracena = MAPA + put
    if os.path.exists(vracena) and sha256(vracena) == sazetak:
        ispravne += 1
    else:
        greske.append(put)
for g in greske:
    log.warning("ne odgovara: " + g)
log.info("ispravno vraceno: %d od %d" % (ispravne, len(popis)))

shutil.rmtree(MAPA)
log.info("vraceni podaci obrisani: " + MAPA)

if not greske:
    status = "OK"
else:
    status = "GRESKA"
log.info("REZULTAT: %s  (RTO %s s)" % (status, rto))
posalji_mail("Test oporavka: " + status,
             "Ispravno vraceno: %d od %d\nRTO: %s s\nMapa: %s\n" % (ispravne, len(popis), rto, MAPA))
