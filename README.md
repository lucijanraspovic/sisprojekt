# Implementacija, testiranje i procjena robusne strategije sigurnosnog kopiranja

Projekt iz kolegija **Sigurnost informacijskih sustava**, Fakultet organizacije i informatike, Varaždin, 2026.

**Tim 30:** Domagoj Pezer, Martin Premar, Lucijan Raspović, Lana Savić

## O projektu

Za zamišljenu malu tvrtku izveli smo strategiju sigurnosnog kopiranja na tri virtualna stroja (VirtualBox, Ubuntu Server 24.04) i zatim je testirali. Podaci se kopiraju s dva neovisna alata, **Baculom** i **Duplicityjem**, po GFS rasporedu. Kopije su šifrirane u prijenosu i na disku. Python skripta svaku noć provjerava cjelovitost podataka, upozorava na mogući ransomware, uklanja duplikate i šalje obavijest e-mailom. Test-server jednom tjedno automatski provjerava oporavak.

![Arhitektura sustava](dijagram/arhitektura-sustava.png)

| Stroj | IP adresa | Uloga |
|---|---|---|
| client | 192.168.100.10 | podaci tvrtke i MySQL baza, Bacula File Daemon, Duplicity, Python provjera |
| backup-server | 192.168.100.20 | Bacula Director i Storage Daemon, pohrana kopija, SFTP |
| test-server | 192.168.100.30 | testna okolina s dijelom podataka i maskiranom bazom, testovi t1–t8 |

## Sadržaj repozitorija

| Mapa | Što sadrži |
|---|---|
| [dokumentacija](dokumentacija) | projektna dokumentacija (PDF) |
| [prezentacija](prezentacija) | prezentacija projekta (PDF i PowerPoint) |
| [dijagram](dijagram) | dijagram arhitekture (PNG i izvorna draw.io datoteka) |
| [skripte](skripte) | sve Python i Bash skripte korištene u projektu |
| [konfiguracija](konfiguracija) | ključni dijelovi konfiguracije (Bacula, PKI ključevi, SSH, Postfix, cron) |
| [snimke-zaslona](snimke-zaslona) | snimke zaslona iz virtualnih strojeva kao dokaz rada i testova |

Dokumentaciju najlakše je otvoriti ovdje: [Dokumentacija (PDF)](dokumentacija/Tim30.pdf).

## Skripte

| Skripta | Stroj | Svrha |
|---|---|---|
| `backup-provjera.py` | client | SHA-256 popis datoteka, ransomware alarm, duplikati, Duplicity kopija, log, e-mail |
| `test-oporavka.py` | test-server | tjedni automatski test oporavka i usporedba sažetaka |
| `maskiranje.sh` | test-server | uvoz dumpa u bazu `firma_test` i maskiranje osobnih podataka |
| `ciscenje.sh` | test-server | traženje i trajno brisanje ostataka pravih podataka |
| `usporedba.sh` | test-server | usporedba ugovora vraćenih iz Bacula i Duplicity kopije |
| `duplicity-stanje.sh`, `kompresija.sh` | client, backup-server | stanje Duplicity lanca, provjera kompresije |
| `postavi-client.sh`, `postavi-server.sh`, `postavi-test.sh` | svaki na svom stroju | postavljanje skripti, Postfixa i cron zadataka |
| `t1-nmap.sh` … `t8-disk.sh` | test-server (t8 na backup-serveru) | sigurnosni testovi i testovi oporavka |

Skripte smo u virtualne strojeve prenosili kao ISO datoteku montiranu na `/mnt`, pa se međusobno pozivaju preko te putanje, na primjer:

```bash
sudo mount -o ro /dev/sr0 /mnt
sudo bash /mnt/postavi-test.sh
```

Instalacija i osnovna konfiguracija Bacule i Duplicityja opisane su u 3. poglavlju dokumentacije.

## Rezultati testova

| Test | Scenarij | Rezultat |
|---|---|---|
| t1 | skeniranje portova (nmap) | otvoreni samo potrebni portovi (client: 22, 9102; backup-server: 22, 9103) |
| t2 | SSH prijava lozinkom | odbijena: „Permission denied (publickey)” |
| t3 | prisluškivanje prometa tijekom vraćanja | 272 paketa, tekst dokumenata 0 puta |
| t4 | čitanje i izmjena Duplicity kopije | sadržaj nečitljiv, izmjenu otkriva `duplicity verify` |
| t5 | brisanje datoteke | vraćena za 0,79 s, isti SHA-256 |
| t6 | brisanje baze | vraćena za 0,04 s, 5 od 5 zaposlenika |
| t7 | simulacija ransomwarea | nakon povrata 22 od 22 ispravne datoteke, 0,87 s |
| t8 | čitanje Bacula volumena bez ključa | 0 čitljivih redaka (prije PKI šifriranja 41 od 41 datoteke) |

Svi oporavci trajali su nekoliko sekundi, uz cilj (RTO) od dva sata. Najveći mogući gubitak podataka (RPO) je jedan dan. Testovi su otkrili pet slabosti koje smo popravili i ponovno testirali. Detalji su u 4. i 5. poglavlju dokumentacije.

## Napomene

- Lozinke, GPG ključevi i privatni PKI ključevi nisu u repozitoriju.
- Glavno ograničenje je nepostojanje kopije izvan lokacije, jer su sva tri stroja na jednom računalu.
- U projektu smo koristili AI asistenta Claude (Anthropic). Njegov doprinos opisan je u 7. poglavlju dokumentacije.
