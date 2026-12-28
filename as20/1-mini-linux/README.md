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
| Möjliga sårbarheter | läsbar `/etc/shadow`, SUID-filer, skrivbara filer i `/etc`, schemalagda jobb, capabilities, osäkra mappar i `PATH` |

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

## Bonus: kontroller från LinPEAS

Två kontroller bygger på källkoden i
[LinPEAS](https://github.com/peass-ng/PEASS-ng/tree/master/linPEAS)
(commit `d97fdbd`). De är märkta med `[LinPEAS]` i skriptet.

| Kontroll | Original i LinPEAS | Varför den är intressant |
|---|---|---|
| Capabilities | `getcap -r / 2>/dev/null \| head -n 51` i `4_Capabilities.sh` | Ett program med t.ex. `cap_setuid` kan ge root-rättigheter utan att vara en SUID-fil |
| Osäkra mappar i `PATH` | `echo "$OLDPATH" \| sed ...` i `4_Path.sh` | I en skrivbar mapp kan en angripare lägga ett falskt program som någon annan kör |

Båda är anpassade: den första söker bara i programmappar, och den andra testar
varje mapp med `-w` i stället för att färgmarkera texten.

## Exempel på körning

![Skärmdump av script.sh](dump.png)

## Varning

Kör bara skriptet på system som du äger eller har tillstånd att testa.
