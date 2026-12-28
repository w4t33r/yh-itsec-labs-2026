# Övning 0 och 1: RECON-skript för Linux

`script.sh` är ett Bash-skript som automatiskt samlar in information om ett
Linux-system. Det motsvarar den första fasen i ett säkerhetstest
(rekognosering) och ger en överblick över systemet och möjliga brister.

Skriptet läser bara information. Det ändrar inget på systemet.

## Vad skriptet samlar in

| Kategori | Information |
|---|---|
| Användare | aktuell användare, konton med inloggningsskal, inloggade, sudo-rättigheter |
| Program / system | kernel, distribution, sudo-version, väntande uppdateringar |
| Hårdvara | processor, minne, diskutrymme |
| Nätverk | IP-adresser, routingtabell, portar som lyssnar |
| Aktiva tjänster | tjänster som körs, program som körs som root |
| Möjliga sårbarheter | läsbar `/etc/shadow`, SUID-filer, skrivbara filer i `/etc`, schemalagda jobb |

## Så kör du skriptet

```bash
chmod +x script.sh
./script.sh
```

Spara resultatet i en fil:

```bash
./script.sh > data.txt
```

Utdatafiler kan innehålla känslig information om systemet. Därför blockeras
`*.txt` i `.gitignore` och laddas inte upp till GitHub.

## Krav

- Linux med Bash
- Inga extra program behövs. Saknas ett kommando används ett alternativ
  (t.ex. `ifconfig` i stället för `ip`), eller så skrivs ett meddelande ut och
  skriptet fortsätter.
- Fungerar utan `sudo`, men visar mer information som root.

Testat på Ubuntu 26.04 (WSL 2), både som root och som vanlig användare.

## Exempel på körning

![Skärmdump av script.sh](dump.png)

## Varning

Kör bara skriptet på system som du äger eller har tillstånd att testa.
