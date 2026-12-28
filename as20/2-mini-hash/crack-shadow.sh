#!/bin/bash
#
# Ordlisteattack mot lösenordshashar från /etc/shadow med John the Ripper
#
# Användning:
#   ./crack-shadow.sh <shadow-fil> [ordlista]
#   ./crack-shadow.sh '<shadow-rad>' [ordlista]
#
# Exempel:
#   sudo tail -n 1 /etc/shadow > shadow.txt
#   ./crack-shadow.sh shadow.txt
#
# En shadow-rad måste stå inom enkla citattecken ('...'),
# annars byter Bash ut $y$ mot tomma variabler.
#
# Kör bara skriptet mot konton som du äger eller har tillstånd att testa.
#
# Author:      w4t33r
# Last Update: 2026-12-28

INDATA="$1"
ORDLISTA="${2:-/usr/share/wordlists/rockyou.txt}"

# John ligger i sbin på Kali och Debian
PATH="$PATH:/usr/sbin:/sbin"

fel() {
    echo "ERROR: $1" >&2
    exit 1
}

# --------------------------------------------------
# 1. Kontrollera indata och program
# --------------------------------------------------
if [ -z "$INDATA" ]; then
    echo "Användning: $0 <shadow-fil | 'shadow-rad'> [ordlista]"
    exit 1
fi

command -v john > /dev/null 2>&1 || fel "john är inte installerat (sudo apt install john)"

# Tillfällig arbetsmapp som bara vi kan läsa. Den tas alltid bort när skriptet slutar.
umask 077
TMP=$(mktemp -d) || fel "Kunde inte skapa en tillfällig mapp"
trap 'rm -rf "$TMP"' EXIT
trap 'exit 130' INT TERM
HASHFIL="$TMP/hashar.txt"

# --------------------------------------------------
# 2. Plocka ut användarnamn och hash
# --------------------------------------------------
# En shadow-rad: användare:hash:senast ändrat:min:max:varning:::
# Bara fält 1 och 2 behövs. Riktiga hashar börjar med $,
# medan låsta konton har * eller ! och hoppas över.
if [ -f "$INDATA" ]; then
    [ -r "$INDATA" ] || fel "Kan inte läsa $INDATA (krävs sudo?)"
    cat "$INDATA"
else
    printf '%s\n' "$INDATA"
fi | tr -d '\r' | awk -F: '$2 ~ /^\$/ {print $1 ":" $2}' > "$HASHFIL"

[ -s "$HASHFIL" ] || fel "Hittade ingen lösenordshash i indatan"

echo "[*] Hashar som ska testas:"
# Prefixet mellan de två första $ visar algoritmen
awk -F'[:$]' '{
    namn["y"] = "yescrypt"; namn["6"] = "SHA-512 crypt"
    namn["5"] = "SHA-256 crypt"; namn["1"] = "MD5 crypt"
    print "    " $1 ": " ($3 in namn ? namn[$3] : "okänd typ ($" $3 "$)")
}' "$HASHFIL"

# --------------------------------------------------
# 3. Se till att ordlistan finns
# --------------------------------------------------
if [ ! -f "$ORDLISTA" ]; then
    # På Kali är rockyou packad från början (rockyou.txt.gz)
    [ -f "$ORDLISTA.gz" ] || fel "Hittar inte ordlistan $ORDLISTA"
    echo "[*] Packar upp $ORDLISTA.gz tillfälligt ..."
    gunzip -c "$ORDLISTA.gz" > "$TMP/ordlista.txt" || fel "Kunde inte packa upp ordlistan"
    ORDLISTA="$TMP/ordlista.txt"
fi

# --------------------------------------------------
# 4. Kör John the Ripper
# --------------------------------------------------
# John har inget eget format för yescrypt. --format=crypt använder systemets
# egen crypt-funktion, som klarar yescrypt och de äldre typerna.
echo "[*] Startar John (tryck på mellanslag för status) ..."
john --format=crypt --wordlist="$ORDLISTA" "$HASHFIL" || fel "John avslutades med ett fel"

echo ""
echo "[!] Resultat (john --show):"
john --format=crypt --show "$HASHFIL"
