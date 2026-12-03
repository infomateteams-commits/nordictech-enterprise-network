# Rapport – Slutuppgift 6: NordicTech AB

## 1. Slutresultat

Beskriv vad du byggde och vilka krav som uppfylldes. Ta med:
- företagets nätverk och de tre virtuella switcharna
- IP-plan och fasta adresser
- Linuxrouter och routingtester
- brandväggsregler och resultat från säkerhetstester
- SSH och användarnas behörigheter
- intern webbplats
- rsync-backup, Bash, Cron, loggning och återställning
- skärmbilder eller terminalutskrifter som bevis

Skriv endast att en funktion fungerar om du själv har testat den.

## 2. Beskrivning av vad som varit en utmaning

Beskriv minst två verkliga problem från arbetet. För varje problem:
1. Vad märkte du?
2. Vilket kommando eller test använde du för att hitta felet?
3. Vad var orsaken?
4. Hur löste du problemet?
5. Hur kontrollerade du att lösningen fungerade?

Möjliga områden är IP-adresskonflikter, fel default gateway, routing, brandväggsregler, SSH-behörigheter eller Cron.

## 3. Hur detta nätverk kan förbättras

Diskutera realistiska förbättringar, till exempel:
- ett separat servernätverk/DMZ i stället för att servrar delar nät med vanliga klienter
- SSH-nycklar i stället för lösenord
- starkare autentisering och central användarhantering
- VLAN och redundant router/switch i fysisk miljö
- backup utanför samma värd, kryptering och testad återläsning
- övervakning med larm, logghantering och regelbunden uppdatering
- begränsa brandväggsregler till endast nödvändiga portar

Förklara varför varje förbättring skulle göra nätverket säkrare eller mer driftsäkert.
