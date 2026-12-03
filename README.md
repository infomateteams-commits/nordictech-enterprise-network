# NordicTech AB – komplett företagsnätverk

Detta är ett Docker Compose-projekt för GitHub Codespaces. Det bygger tre separata Docker bridge-nätverk (virtuella switchar), en Linuxrouter, fyra klientdatorer plus en gästklient, webbserver, filserver och backupserver.

> **Viktigt:** Jag kan inte testa Docker i din specifika Codespace här. Projektet är uppbyggt med fasta och icke-överlappande IP-adresser, explicit gateway, nftables i routern och separata kontrollsteg. Kör testerna i ordning. Om din Codespace begränsar `NET_ADMIN` eller nftables kan vissa routerfunktioner blockeras av miljön.

## 1. Förutsättningar

I GitHub Codespaces terminal:

```bash
docker --version
docker compose version
```

## 2. Städa bort den gamla Compose-miljön

Kör detta **innan** du ersätter din gamla `docker-compose.yml`, medan den gamla filen fortfarande ligger kvar:

```bash
docker compose down --remove-orphans
```

Det tar bort gamla projektcontainrar och nätverk, men tar inte bort Docker-volymer. Kör **inte** `docker compose down -v` om du vill behålla data i volymer.

Spara sedan de nya projektfilerna i samma repository. Kontrollera att mappstrukturen är komplett:

```text
.
├── docker-compose.yml
├── web/index.html
├── configs/router/firewall.nft
├── scripts/router/start-router.sh
├── scripts/fileserver/start-fileserver.sh
├── scripts/backup/start-backup.sh
├── scripts/backup/backup.sh
├── logs/
└── documentation/
```

Skapa loggmappen om den inte finns:

```bash
mkdir -p logs web
```

Kontrollera att `web/index.html` är en **fil**, inte en katalog:

```bash
ls -ld web web/index.html
file web/index.html
```

Webbservern monterar nu hela `web/`-mappen till Nginx dokumentrot. Det gör att bind-mounten fungerar så länge `web/` är en katalog och `index.html` ligger inuti den.

## 3. Validera Compose-filen

```bash
docker compose config
```

Om kommandot visar en YAML- eller konfigurationsmiss ska du rätta den innan du startar något.

## 4. Starta hela miljön

```bash
docker compose up -d
```

Första starten kan ta lite tid eftersom Alpine-containrarna installerar sina paket. Kontrollera status:

```bash
docker compose ps
```

Kontrollera loggar om en container inte är `Up`:

```bash
docker compose logs router
docker compose logs fileserver
docker compose logs backupserver
```

## 5. Kontrollera de tre virtuella switcharna

```bash
docker network ls
```

Du ska se:
- `nordictech_it_net`
- `nordictech_office_net`
- `nordictech_guest_net`

Kontrollera gateways:

```bash
docker network inspect nordictech_it_net --format '{{range .IPAM.Config}}Subnet={{.Subnet}} Gateway={{.Gateway}}{{end}}'
docker network inspect nordictech_office_net --format '{{range .IPAM.Config}}Subnet={{.Subnet}} Gateway={{.Gateway}}{{end}}'
docker network inspect nordictech_guest_net --format '{{range .IPAM.Config}}Subnet={{.Subnet}} Gateway={{.Gateway}}{{end}}'
```

Gateway ska vara `.1` i varje nät. Linuxroutern använder `.254` på respektive nät.

## 6. Kontrollera klienternas IP-adresser och gateway

```bash
docker exec nt-pc1 ip addr
docker exec nt-pc1 ip route
docker exec nt-pc3 ip addr
docker exec nt-pc3 ip route
```

Förväntat:
- PC1: `192.168.10.10/24`, default via `192.168.10.254`
- PC2: `192.168.10.11/24`, default via `192.168.10.254`
- PC3: `192.168.20.10/24`, default via `192.168.20.254`
- PC4: `192.168.20.11/24`, default via `192.168.20.254`
- Guest-PC: `192.168.30.10/24`, default via `192.168.30.254`

## 7. Kontrollera Linuxroutern

```bash
docker exec nt-router ip -br addr
docker exec nt-router ip route
docker exec nt-router cat /proc/sys/net/ipv4/ip_forward
docker exec nt-router nft list ruleset
```

`ip_forward` ska visa `1`. Routern ska ha `.254` på alla tre nätverk. Interfaceordningen (eth0/eth1/eth2) kan variera; använd IP-adresserna för att identifiera näten.

Kontrollera även servrarnas standardgateway:

```bash
docker exec nt-webserver ip route
docker exec nt-fileserver ip route
docker exec nt-backupserver ip route
```

De ska visa `default via 192.168.20.254`. Filservern och backupservern behöver `NET_ADMIN` för att deras startskript ska kunna ändra standardgateway från Dockers `.1` till Linuxrouterns `.254`. Den behörigheten är tillagd i Compose-filen.

## 8. Testa routing och brandvägg

Testa att PC1 når sin router:

```bash
docker exec nt-pc1 ping -c 3 192.168.10.254
```

Testa att PC3 når sin router:

```bash
docker exec nt-pc3 ping -c 3 192.168.20.254
```

Testa tillåten trafik IT → kontor:

```bash
docker exec nt-pc1 ping -c 3 192.168.20.10
```

Det ska fungera enligt brandväggens regel 1.

Testa blockerad trafik kontor → IT:

```bash
docker exec nt-pc3 ping -c 3 192.168.10.10
```

Det ska misslyckas enligt regel 2.

Testa blockerad trafik gäst → kontor:

```bash
docker exec nt-guest-pc ping -c 3 192.168.20.10
```

Det ska misslyckas enligt regel 4.

Visa brandväggens räknare:

```bash
docker exec nt-router nft list chain inet filter forward
```

## 9. Testa webbservern

Från PC1:

```bash
docker exec nt-pc1 curl -i http://192.168.20.100
```

Du ska få HTTP-svar `200 OK` och HTML-innehåll från NordicTech AB. Guest-PC ska inte kunna nå webbservern:

```bash
docker exec nt-guest-pc curl --connect-timeout 3 http://192.168.20.100
```

Det kommandot ska misslyckas eller få timeout.

## 10. Testa SSH och behörigheter

Anslut från PC1 till filservern:

```bash
docker exec -it nt-pc1 ssh -o StrictHostKeyChecking=accept-new itadmin@192.168.20.110
```

Testlösenord för skol-labben: `LabOnly-IT-123!`

Efter inloggning:

```bash
whoami
ls -l /srv/company
touch /srv/company/IT/it-test.txt
```

`itadmin` ska kunna skriva i IT-mappen. Försök skriva i Finance-mappen; det ska nekas:

```bash
touch /srv/company/Finance/it-should-fail.txt
```

Avsluta med `exit`. Testa `financeuser` från PC3:

```bash
docker exec -it nt-pc3 ssh -o StrictHostKeyChecking=accept-new financeuser@192.168.20.110
```

Testlösenord: `LabOnly-Finance-123!`

Testa att `financeuser` kan skriva i `/srv/company/Finance` men inte `/srv/company/IT`.

Konton och lösenord är endast för den här skol-labben. Använd aldrig dessa lösenord i riktiga system.

## 11. Testa backup manuellt först

Skapa en fil på filservern:

```bash
docker exec nt-fileserver sh -c 'echo "Backup-test NordicTech" > /srv/company/Shared/backup-test.txt'
```

Kör backup manuellt:

```bash
docker exec nt-backupserver /bin/bash /scripts/backup.sh
```

Lista snapshots:

```bash
docker exec nt-backupserver ls -1 /backup
```

Kontrollera loggen på Codespaces:

```bash
cat logs/backup.log
```

Du ska se `STATUS: SUCCESS`. Cron är konfigurerat att köra samma script var femte minut.

## 12. Testa Cron

Kontrollera crontab:

```bash
docker exec nt-backupserver crontab -l
```

Förväntad rad:

```text
*/5 * * * * /bin/bash /scripts/backup.sh
```

Efter fem minuter ska en ny tidsstämplad katalog finnas i `/backup` och en ny post i `logs/backup.log`.

## 13. Testa återställning av en borttagen fil

Ta först en backup (steg 11). Ta sedan bort originalfilen:

```bash
docker exec nt-fileserver rm /srv/company/Shared/backup-test.txt
```

Kontrollera att filen är borta:

```bash
docker exec nt-fileserver ls -l /srv/company/Shared
```

Återställ innehållet från den senaste snapshoten:

```bash
docker exec nt-backupserver sh -c 'LATEST=$(ls -1 /backup | sort | tail -n 1); echo "Restoring $LATEST"; rsync -av "/backup/$LATEST/" /data/'
```

Kontrollera filen:

```bash
docker exec nt-fileserver cat /srv/company/Shared/backup-test.txt
```

**Viktigt:** Backupscriptet skapar tidsstämplade kopior och använder inte `--delete`. Därför finns tidigare versioner kvar när en fil raderas från originalet.

## 14. Simulera två nätverksfel

### Fel A – Stäng av routing tillfälligt

```bash
docker exec nt-router sh -c 'echo 0 > /proc/sys/net/ipv4/ip_forward'
docker exec nt-pc1 ping -c 3 192.168.20.10
```

Ping ska misslyckas. Felsök genom att kontrollera:

```bash
docker exec nt-router cat /proc/sys/net/ipv4/ip_forward
```

Åtgärda:

```bash
docker exec nt-router sh -c 'echo 1 > /proc/sys/net/ipv4/ip_forward'
```

Testa PC1 → PC3 igen. Det ska fungera.

### Fel B – Stoppa webbservern

```bash
docker stop nt-webserver
docker exec nt-pc1 curl --connect-timeout 3 http://192.168.20.100
```

Anslutningen ska misslyckas. Felsök:

```bash
docker compose ps
docker logs nt-webserver
```

Åtgärda:

```bash
docker start nt-webserver
docker exec nt-pc1 curl -i http://192.168.20.100
```

Dokumentera symptom, orsak, åtgärd och resultat i `documentation/troubleshooting.md`.

## 15. Spara och publicera i GitHub

```bash
git add .
git commit -m "Build NordicTech enterprise network"
git push
```

Backup-loggen är ignorerad av Git eftersom den växer över tid. Ta en skärmbild av loggen eller kopiera ett kort utdrag till rapportens bilagor som bevis.

## 16. Stäng av miljön

```bash
docker compose down
```

Detta tar bort containrar och nätverk men behåller de namngivna volymerna. Använd inte `-v` om du vill behålla filer och backup-snapshots.

## 17. Kända begränsningar och förbättringar

- Nätverkssegmenten är Docker bridge-nätverk som simulerar virtuella switchar. De är inte fysiska switchar eller 802.1Q VLAN.
- IT, kontor/servrar och gäster är tre separata nät. Servrarna delar kontorsnät med PC3/PC4 för att hålla uppgiften till tre nätverk. I ett riktigt företag bör servrarna flyttas till en separat serverzon/DMZ.
- Backupservern läser filserverns beständiga Docker-volym direkt. För en mer realistisk driftsmiljö kan backup gå över nätverket via SSH/rsync till en separat värd.
- Cron kör var femte minut för demonstration. I produktion bör schemat, retention, kryptering och extern lagring planeras.
- Testlösenorden är endast labbuppgifter. I produktion används SSH-nycklar, stark autentisering och hemlighetshantering.
