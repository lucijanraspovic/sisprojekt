# Implementacija, testiranje i procjena robusne strategije sigurnosnog kopiranja

Projekt iz kolegija **Sigurnost informacijskih sustava**, Fakultet organizacije i informatike, Varaždin, 2026.

**Tim 30:** Domagoj Pezer, Martin Premar, Lucijan Raspović, Lana Savić

## O projektu

Za zamišljenu malu tvrtku izveli smo strategiju sigurnosnog kopiranja na tri virtualna stroja (VirtualBox, Ubuntu Server 24.04) i zatim je testirali. Podaci se kopiraju s dva neovisna alata, **Baculom** i **Duplicityjem**, po GFS rasporedu. Kopije su šifrirane u prijenosu i na disku. Python skripta svaku noć provjerava cjelovitost podataka, upozorava na mogući ransomware, uklanja duplikate i šalje obavijest e-mailom. Test-server jednom tjedno automatski provjerava oporavak.


| Stroj | IP adresa | Uloga |
|---|---|---|
| client | 192.168.100.10 | podaci tvrtke i MySQL baza, Bacula File Daemon, Duplicity, Python provjera |
| backup-server | 192.168.100.20 | Bacula Director i Storage Daemon, pohrana kopija, SFTP |
| test-server | 192.168.100.30 | testna okolina s dijelom podataka i maskiranom bazom, testovi t1–t8 |

## Sadržaj repozitorija

| Mapa | Što sadrži |
|---|---|
| [dokumentacija](dokumentacija) | projektna dokumentacija (PDF) |
| [prezentacija](prezentacija) | prezentacije projekta (PDF) |
| [dijagram](dijagram) | dijagram arhitekture (PNG i izvorna draw.io datoteka) |
| [skripte](skripte) | sve Python i Bash skripte korištene u projektu |
| [konfiguracija](konfiguracija) | ključni dijelovi konfiguracije (Bacula, PKI ključevi, SSH, Postfix, cron) |
| [snimke-zaslona](snimke-zaslona) | snimke zaslona iz virtualnih strojeva kao dokaz rada i testova |


## Napomena

- Lozinke, GPG ključevi i privatni PKI ključevi nisu u repozitoriju!
