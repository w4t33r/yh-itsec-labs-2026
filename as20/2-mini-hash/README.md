# Övning 2: MD5 Hash Cracker med Hashcat

Övningen visar varför MD5 och korta numeriska lösenord är osäkra. Ett skript
skapar lösenord och sparar bara deras MD5-hashar. Ett annat skript knäcker
hasharna med Hashcat och en mask-attack.

## Password policy

| Regel | Värde |
|---|---|
| Längd | 11 tecken |
| Tillåtna tecken | siffror `[0-9]` |
| Antal kombinationer | 10^11 (100 miljarder) |
| Slumpgenerator | `secrets` (kryptografiskt säker) |
| Hash | MD5 utan salt |

Policyn är svag med flit, så att hasharna går att knäcka i en virtuell maskin.
För riktiga system behövs längre lösenord med fler teckentyper och en
långsam hashfunktion med salt, t.ex. Argon2.

## Filer

| Fil | Beskrivning |
|---|---|
| `safe-hash.py` | skapar 10 slumpmässiga lösenord och skriver bara ut MD5-hasharna |
| `my_passwords.txt` | de 10 hashar som labbpartnern knäckte |
| `crack-hash.sh` | knäcker MD5-hashar med Hashcat |
| `pwned.png` | labbpartnerns bevis: 10/10 knäckta |
| `ssm-pin2/` | bonus 1: PIN-kod med upprepad hashning |
| `crack-shadow.sh` | bonus 2: ordlisteattack mot `/etc/shadow`-hashar |

## Så kör du skripten

Skapa nya hashar:

```bash
./safe-hash.py > hashar.txt
wc -l hashar.txt        # ska visa 10
```

Lösenorden visas aldrig, bara deras hashar.

Knäck hasharna. Masken `?d` betyder en siffra, så 11 siffror blir `?d` 11 gånger:

```bash
./crack-hash.sh my_passwords.txt ?d?d?d?d?d?d?d?d?d?d?d
```

Krav: `python3` och `hashcat`. I en virtuell maskin kan även
`pocl-opencl-icd` behövas.

## Bonus 1: SSM-PIN2

Se [ssm-pin2](ssm-pin2/).

## Bonus 2: ordlisteattack med John the Ripper

`crack-shadow.sh` testar lösenord från en ordlista mot hashar från
`/etc/shadow`, t.ex. yescrypt (`$y$`) som Kali använder.

```bash
sudo tail -n 1 /etc/shadow > shadow.txt
./crack-shadow.sh shadow.txt
```

Det går också att skicka in raden direkt. Använd enkla citattecken, annars
tolkar Bash `$y$` som variabler:

```bash
./crack-shadow.sh '<shadow-rad>'
```

Skriptet gör följande:

1. Tar ut användarnamn och hash (fält 1 och 2) till en tillfällig fil. Låsta
   konton med `*` eller `!` hoppas över.
2. Kontrollerar att ordlistan finns. Standard är
   `/usr/share/wordlists/rockyou.txt`, och `rockyou.txt.gz` packas upp vid behov.
   En egen ordlista kan anges som andra argument.
3. Kör John med ordlistan och visar resultatet med `john --show`.
4. Tar bort de tillfälliga filerna.

`unshadow` behövs inte, eftersom skriptet själv skapar formatet
`användare:hash` som John kan läsa.

Hashformatet i yescrypt:

```
$y$   j9T$        usaPcD.bDqXgaTaDvVGid1$   yhDKc5qBweKjG8AmcQbpkITvu4/2nSYTrT/98SgYln4
typ   parametrar  salt                      själva hashen
```

Yescrypt gör varje gissning långsam, men det hjälper inte om lösenordet finns i
en ordlista. Testat med John 1.9.0 på Ubuntu 26.04, med exempelhashen från
övningen och en kort egen ordlista.

Krav: `john`.

## 🏴 Pwned

Alla 10 MD5-hashar i `my_passwords.txt` knäcktes med Hashcat och
en mask-attack mot 11-siffriga numeriska lösenord. Recovered: 10/10 på
drygt 27 minuter.

![Pwned](pwned.png)

> All 10 password hashes cracked in under 30 minutes using a mask attack
> (`?d` × 11) in Hashcat! Try harder next time. 🔓

## Varning

Knäck bara hashar och konton som du äger eller har tillstånd att testa.
