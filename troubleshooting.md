# Felsökning – fyll i efter dina tester

## Fel 1 – Routing mellan IT och kontor fungerar inte

- **Symptom:**
- **Kontroller:** `ip addr`, `ip route`, `ip_forward`, `nft list ruleset`
- **Orsak:**
- **Åtgärd:**
- **Resultat efter åtgärd:**

## Fel 2 – Webbservern svarar inte

- **Symptom:**
- **Kontroller:** `docker compose ps`, `docker logs nt-webserver`, `curl http://192.168.20.100`
- **Orsak:**
- **Åtgärd:**
- **Resultat efter åtgärd:**

## Fel 3 – Backup körs inte

- **Symptom:**
- **Kontroller:** `docker logs nt-backupserver`, `cat logs/backup.log`, `docker exec nt-backupserver crontab -l`
- **Orsak:**
- **Åtgärd:**
- **Resultat efter åtgärd:**
