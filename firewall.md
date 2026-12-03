# Brandvägg – NordicTech AB

Brandväggen körs i Linuxroutern med nftables. Reglerna finns i `configs/router/firewall.nft`.

| Regel | Trafik | Åtgärd | Syfte |
|---|---|---|---|
| 1 | IT (192.168.10.0/24) till kontor (192.168.20.0/24) | Tillåt | IT kan nå kontorets klienter och servrar |
| 2 | Kontor till IT | Blockera nya anslutningar | Skyddar IT-nätverket från initiativ från kontorsnätet |
| 3 | Gäster till IT | Blockera | Gäster får inte nå IT-enheter |
| 4 | Gäster till kontor/servrar | Blockera | Gäster får inte nå interna servrar |
| 5 | Etablerade anslutningar | Tillåt svarstrafik | Tillåter svar på anslutningar som redan godkänts |

Forward-kedjans standardpolicy är `drop`, alltså blockeras trafik som inte uttryckligen tillåts.

## Testkommandon

```bash
docker exec nt-router nft list ruleset

docker exec nt-pc1 ping -c 3 192.168.20.10
docker exec nt-pc3 ping -c 3 192.168.10.10
docker exec nt-guest-pc ping -c 3 192.168.20.10
```

Förväntat: PC1 till PC3 fungerar. PC3 till PC1 blockeras. Guest-PC till PC3 blockeras.

**Begränsning:** Trafik mellan enheter i samma Docker bridge-nätverk går direkt via den virtuella switchen och passerar inte Linuxroutern. Brandväggsreglerna i routern filtrerar därför trafik mellan nätverken, inte all trafik inom samma nätverk.
