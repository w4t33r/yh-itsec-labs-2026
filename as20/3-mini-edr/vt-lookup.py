#!/usr/bin/env python3
"""
Slår upp en SHA-256-hash i VirusTotal (API v3).

API-nyckeln läses från miljövariabeln VT_API_KEY, eller från filen .env i samma
mapp som skriptet. Den ska aldrig sparas i koden, och .env ska finnas i .gitignore.

Innehåll i .env:
    VT_API_KEY=<din nyckel>

Användning:
    python vt-lookup.py <sha256>

Gratiskonton får göra högst 4 anrop per minut och 500 per dygn.

Author:      w4t33r
Last Update: 2026-12-28
"""

import json
import os
import re
import sys
import urllib.error
import urllib.request
from pathlib import Path

API_URL = "https://www.virustotal.com/api/v3/files/"

# Förklaringar till vanliga HTTP-felkoder
FELKODER = {
    401: "API-nyckeln saknas eller är felaktig (401).",
    403: "API-nyckeln saknar behörighet för detta anrop (403).",
    404: "Hashen är okänd för VirusTotal (404). Det betyder inte att filen är säker.",
    429: "För många anrop (429). Vänta en minut och försök igen.",
}


def läs_api_nyckel():
    """Hämtar API-nyckeln från miljövariabeln eller från .env bredvid skriptet."""
    nyckel = os.environ.get("VT_API_KEY")
    if nyckel:
        return nyckel.strip()

    env_fil = Path(__file__).resolve().parent / ".env"
    if env_fil.is_file():
        # utf-8-sig klarar även filer som Windows har sparat med BOM
        for rad in env_fil.read_text(encoding="utf-8-sig").splitlines():
            namn, _, värde = rad.partition("=")
            if namn.strip() == "VT_API_KEY":
                return värde.strip().strip("\"'")
    return None


def hämta_rapport(sha256, api_nyckel):
    """Hämtar filrapporten från VirusTotal som en dictionary."""
    anrop = urllib.request.Request(
        API_URL + sha256,
        headers={"x-apikey": api_nyckel, "accept": "application/json"},
    )
    with urllib.request.urlopen(anrop, timeout=15) as svar:
        return json.load(svar)


def visa_rapport(sha256, rapport):
    """Skriver ut en kort sammanfattning av rapporten."""
    attribut = rapport["data"]["attributes"]
    statistik = attribut["last_analysis_stats"]
    skadlig = statistik.get("malicious", 0)
    misstänkt = statistik.get("suspicious", 0)
    hotnamn = attribut.get("popular_threat_classification", {}).get("suggested_threat_label")

    print(f"[*] SHA-256    : {sha256}")
    print(f"[*] Filnamn    : {attribut.get('meaningful_name', 'okänt')}")
    print(f"[*] Hotnamn    : {hotnamn or 'saknas'}")
    print(f"[*] Skadlig    : {skadlig} av {sum(statistik.values())} motorer")
    print(f"[*] Misstänkt  : {misstänkt}")
    print(f"[*] Länk       : https://www.virustotal.com/gui/file/{sha256}")
    if skadlig or misstänkt:
        print("[!] Filen är flaggad av minst en motor.")
    else:
        print("[+] Ingen motor flaggar filen.")


def main():
    if len(sys.argv) > 1:
        sha256 = sys.argv[1]
    else:
        sha256 = input("Ange SHA-256: ")
    sha256 = sha256.strip().lower()

    # SHA-256 är alltid exakt 64 hexadecimala tecken
    if not re.fullmatch(r"[0-9a-f]{64}", sha256):
        sys.exit("[!] Ogiltig SHA-256: det ska vara 64 tecken, 0-9 och a-f.")

    api_nyckel = läs_api_nyckel()
    if not api_nyckel:
        sys.exit("[!] VT_API_KEY saknas. Lägg den i .env eller i en miljövariabel.")

    try:
        rapport = hämta_rapport(sha256, api_nyckel)
    except urllib.error.HTTPError as e:
        sys.exit(f"[!] {FELKODER.get(e.code, f'VirusTotal svarade med felkod {e.code}.')}")
    except (urllib.error.URLError, TimeoutError) as e:
        sys.exit(f"[!] Kunde inte ansluta till VirusTotal: {e}")

    visa_rapport(sha256, rapport)


if __name__ == "__main__":
    main()
