# IP-plan – NordicTech AB

| Nätverk | Subnät | Docker-gateway | Linuxrouterns adress | Enheter |
|---|---|---|---|---|
| IT | 192.168.10.0/24 | 192.168.10.1 | 192.168.10.254 | PC1, PC2 |
| Kontor/servrar | 192.168.20.0/24 | 192.168.20.1 | 192.168.20.254 | PC3, PC4, webbserver, filserver, backupserver |
| Gäster | 192.168.30.0/24 | 192.168.30.1 | 192.168.30.254 | Guest-PC |

## Fasta adresser

| Enhet | IP-adress | Default gateway |
|---|---|---|
| Router – IT | 192.168.10.254 | – |
| Router – kontor | 192.168.20.254 | – |
| Router – gäster | 192.168.30.254 | – |
| PC1 | 192.168.10.10 | 192.168.10.254 |
| PC2 | 192.168.10.11 | 192.168.10.254 |
| PC3 | 192.168.20.10 | 192.168.20.254 |
| PC4 | 192.168.20.11 | 192.168.20.254 |
| Guest-PC | 192.168.30.10 | 192.168.30.254 |
| Webbserver | 192.168.20.100 | 192.168.20.254 |
| Filserver | 192.168.20.110 | 192.168.20.254 |
| Backupserver | 192.168.20.120 | 192.168.20.254 |

**Viktig skillnad:** `.1` är Docker-nätverkets gateway på värdsidan. `.254` är Linuxrouterns adress på respektive nätverk. Alla klienter och servrar använder `.254` som standardgateway så att svarstrafik till andra subnät går tillbaka genom Linuxroutern. Subnet skrivs som nätverksadressen `.0/24`, aldrig som routerns `.254/24`.

## Nätverkstopologi

Linuxroutern är ansluten till alla tre Docker bridge-nätverk och routar trafik mellan dem. Docker bridge-nätverken representerar de tre virtuella switcharna.
