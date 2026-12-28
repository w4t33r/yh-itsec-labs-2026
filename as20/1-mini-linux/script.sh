#!/bin/bash
#
# Detta skript samlar in grundläggande systeminformation (RECON)
#
# Kan användas för följande attacker:
#   - Privilegieeskalering via sårbar kernel, gammal sudo-version eller SUID-filer
#   - Angrepp mot nätverkstjänster som lyssnar på öppna portar
#   - Lösenordsattacker mot konton som har ett inloggningsskal
#
# Användning:
#   ./script.sh              visar resultatet i terminalen
#   ./script.sh > data.txt   sparar resultatet i en fil
#
# Kör bara skriptet på system som du äger eller har tillstånd att testa.
#
# Källa: två kontroller i avsnitt 6 bygger på LinPEAS (märkta med [LinPEAS])
#   https://github.com/peass-ng/PEASS-ng/tree/master/linPEAS
#
# Author:      w4t33r
# Last Update: 2026-12-28

# Vi använder inte "set -e": ett enskilt fel ska inte avbryta hela insamlingen.

# En vanlig användare saknar ofta sbin i PATH, men t.ex. ifconfig ligger där.
# Den ursprungliga sökvägen sparas, eftersom den kontrolleras i avsnitt 6.
ORIG_PATH="$PATH"
PATH="$PATH:/usr/local/sbin:/usr/sbin:/sbin"

# Färger och clear används bara i en terminal (-t 1 = stdout är en terminal).
# Då blir data.txt ren text utan färgkoder.
if [ -t 1 ]; then
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    RESET='\033[0m'
    clear
else
    GREEN=''
    YELLOW=''
    RESET=''
fi

# Skriver ut en huvudrubrik
rubrik() {
    echo -e "\n${GREEN}[+] $1${RESET}"
}

# Skriver ut en underrubrik
info() {
    echo -e "\n${YELLOW}[*] $1${RESET}"
}

# Kontrollerar om ett kommando finns på systemet
finns() {
    command -v "$1" > /dev/null 2>&1
}

echo -e "${YELLOW}=================================================="
echo " SYSTEMINFO - LINUX"
echo " Körs av: $(id -un) | Datum: $(date '+%Y-%m-%d %H:%M:%S')"
echo -e "==================================================${RESET}"

# --------------------------------------------------
# 1. ANVÄNDARE
# --------------------------------------------------
rubrik "ANVÄNDARE"

info "Aktuell användare och grupper"
id

info "Konton med inloggningsskal"
# sh$ = raden slutar på "sh" (bash, sh, zsh). Fält 1 = namn, 3 = UID, 7 = skal.
grep "sh$" /etc/passwd | cut -d: -f1,3,7

info "Inloggade just nu"
inloggade=$(who)
echo "${inloggade:-Inga hittades}"

info "Sudo-rättigheter för aktuell användare"
# -n = fråga aldrig efter lösenord, annars skulle skriptet stanna här
sudo -n -l 2> /dev/null || echo "Kan inte visas utan lösenord (testa: sudo -l)"

# --------------------------------------------------
# 2. PROGRAM / SYSTEM
# --------------------------------------------------
rubrik "PROGRAM / SYSTEM"

info "Kernel och arkitektur"
uname -a

info "Distribution"
if [ -r /etc/os-release ]; then
    grep "^PRETTY_NAME=" /etc/os-release | cut -d'"' -f2
else
    # Äldre system, t.ex. Metasploitable 2, saknar os-release
    cat /etc/lsb-release /etc/issue 2> /dev/null
fi

info "Sudo-version"
if finns sudo; then
    # Första raden räcker. Ett filter på "Sudo ver" missar sudo-rs (nyare Ubuntu).
    sudo -V 2> /dev/null | head -n 1
else
    echo "sudo är inte installerat"
fi

info "Antal väntande uppdateringar (enligt senaste apt update)"
# -s = simulera, inget installeras
if finns apt-get; then
    apt-get -s upgrade 2> /dev/null | grep -c "^Inst"
else
    echo "apt-get finns inte på systemet"
fi

# --------------------------------------------------
# 3. HÅRDVARA
# --------------------------------------------------
rubrik "HÅRDVARA"

info "Processor"
# /proc/cpuinfo finns även på gamla system som saknar lscpu
grep -m 1 "model name" /proc/cpuinfo | cut -d: -f2 | sed 's/^ *//'
echo "Antal kärnor/trådar: $(grep -c '^processor' /proc/cpuinfo)"

info "Minne (MB)"
# -m i stället för -h, eftersom äldre versioner av free saknar -h
free -m

info "Diskutrymme"
df -h /

# --------------------------------------------------
# 4. NÄTVERK
# --------------------------------------------------
rubrik "NÄTVERK"

info "IP-adresser"
if finns ip; then
    ip addr | grep "inet"
elif finns ifconfig; then
    ifconfig | grep "inet"
else
    echo "Varken ip eller ifconfig finns på systemet"
fi

info "Routingtabell"
if finns ip; then
    ip route
elif finns route; then
    route -n
else
    echo "Varken ip eller route finns på systemet"
fi

info "Portar som lyssnar"
# -t = TCP, -u = UDP, -l = lyssnar, -n = visa portnummer i stället för namn
if finns ss; then
    ss -tuln
elif finns netstat; then
    netstat -tuln
else
    echo "Varken ss eller netstat finns på systemet"
fi

# --------------------------------------------------
# 5. AKTIVA TJÄNSTER
# --------------------------------------------------
rubrik "AKTIVA TJÄNSTER"

info "Tjänster som körs"
# Mappen /run/systemd/system finns bara när systemd styr systemet
if [ -d /run/systemd/system ]; then
    systemctl list-units --type=service --state=running --no-pager --no-legend
else
    echo "systemd används inte, se listan nedan"
fi

info "Program som körs som root"
# $1 = användare, $11 = kommando. Kernel-trådar står inom [ ] och hoppas över.
# sort -u = visa varje program en gång
ps aux | awk '$1 == "root" && $11 !~ /^\[/ {print $11}' | sort -u

# --------------------------------------------------
# 6. FELKONFIGURATIONER OCH MÖJLIGA SÅRBARHETER
# --------------------------------------------------
rubrik "FELKONFIGURATIONER OCH MÖJLIGA SÅRBARHETER"

info "Kan aktuell användare läsa /etc/shadow?"
if [ -r /etc/shadow ]; then
    echo "JA - lösenordshasharna kan läsas (normalt bara som root)"
else
    echo "Nej"
fi

info "SUID-filer (körs med ägarens rättigheter, ofta root)"
# -xdev = stanna på samma filsystem, -perm -4000 = SUID-biten är satt
find / -xdev -perm -4000 -type f 2> /dev/null

info "Filer i /etc som alla kan skriva till"
# -perm -0002 = övriga användare har skrivrättighet
skrivbara=$(find /etc -xdev -type f -perm -0002 2> /dev/null)
echo "${skrivbara:-Inga hittades}"

info "Schemalagda jobb i /etc/crontab"
# grep -v tar bort kommentarer och tomma rader
if [ -r /etc/crontab ]; then
    grep -v -e "^#" -e "^$" /etc/crontab
else
    echo "/etc/crontab saknas eller kan inte läsas"
fi

info "Filer med capabilities [LinPEAS]"
# Capabilities ger ett program en del av root-rättigheterna utan SUID.
# T.ex. cap_setuid på python gör att en vanlig användare kan bli root.
# Original (4_Capabilities.sh): getcap -r / 2>/dev/null | head -n 51
# Ändrat: söker bara i programmappar, det går snabbare än hela /
if finns getcap; then
    capabilities=$(getcap -r /usr /bin /sbin /opt 2> /dev/null | sort -u)
    echo "${capabilities:-Inga hittades}"
else
    echo "getcap finns inte på systemet"
fi

info "Osäkra mappar i PATH [LinPEAS]"
# Kan en användare skriva till en mapp i PATH går det att lägga ett eget "ls" där
# och vänta på att någon annan kör det (PATH hijacking).
# Original (4_Path.sh): echo "$OLDPATH" | sed -E "s,$Wfolders|\./|\.:|:\.,...,g"
# Ändrat: testar varje mapp med -w i stället för att färgmarkera texten
if [ "$(id -u)" -eq 0 ]; then
    echo "Hoppas över: root kan skriva överallt, kör som vanlig användare"
else
    osakra=$(echo "$ORIG_PATH" | tr ':' '\n' | while read -r mapp; do
        case "$mapp" in
            /*) [ -w "$mapp" ] && echo "Skrivbar: $mapp" ;;
            *)  echo "Relativ sökväg: ${mapp:-(tom = aktuell mapp)}" ;;
        esac
    done)
    echo "${osakra:-Inga hittades}"
fi

echo -e "\n${GREEN}[+] Insamlingen är klar${RESET}"
