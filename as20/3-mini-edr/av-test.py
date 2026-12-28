#!/usr/bin/env python3
"""
Testar om antivirus/EDR reagerar på en känd och helt ofarlig testsignatur (EICAR).

Användning:
    python av-test.py            skriver testfilen i mappen Hämtade filer
    python av-test.py C:\\Test    skriver testfilen i en egen mapp

Kör inte skriptet i en produktionsmiljö: det skapar riktiga larm.

Author:      w4t33r
Last Update: 2026-12-28
"""

import hashlib
import platform
import sys
import time
from pathlib import Path

FILNAMN = "AV-TEST-NOT-DANGEROUS.txt"
VÄNTETID = 3  # sekunder som AV/EDR får på sig att reagera

# EICAR-testfilen: ofarlig text som alla antivirusprogram ska känna igen.
# r"..." (raw string) gör att \P bevaras exakt, byte för byte.
eicar_str = r"X5O!P%@AP[4\PZX54(P^)7CC)7}$EICAR-STANDARD-ANTIVIRUS-TEST-FILE!$H+H*"


def kontrollera_os():
    """Avbryter om skriptet inte körs på Windows."""
    system = platform.system()
    if system == "Windows":
        print("[*] Windows upptäckt. Skriptet fortsätter ...")
    elif system == "Linux":
        sys.exit("[!] Linux upptäckt. Detta skript är avsett för Windows.")
    elif system == "Darwin":
        sys.exit("[!] macOS upptäckt. Detta skript är avsett för Windows.")
    else:
        sys.exit(f"[!] Okänt operativsystem ({system}). Detta skript är avsett för Windows.")


def visa_hash():
    """Räknar ut signaturens SHA-256 (en IOC) och skriver ut en länk till VirusTotal."""
    sha256_hash = hashlib.sha256(eicar_str.encode("utf-8")).hexdigest()
    print(f"[*] EICAR SHA-256 : {sha256_hash}")
    print(f"[*] VirusTotal    : https://www.virustotal.com/gui/file/{sha256_hash}")


def av_reagerade(orsak):
    print(f"[!!!] {orsak}")
    print("[!!!] AV har troligen tagit bort filen eller satt den i karantän.")
    print("[---] Din AV/EDR-lösning reagerar på kända virussignaturer.")
    print("[---] Bekräfta i loggen med: .\\get-telemetry.ps1")


def main():
    kontrollera_os()
    visa_hash()

    mapp = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.home() / "Downloads"
    if not mapp.is_dir():
        sys.exit(f"[!] Mappen finns inte: {mapp}")
    testfil = mapp / FILNAMN

    # 1. Skriv testfilen
    try:
        with open(testfil, "w", encoding="ascii") as f:
            f.write(eicar_str)
    except PermissionError as e:
        # Saknad behörighet säger inget om antivirus, så det räknas inte som ett svar
        sys.exit(f"[!] Saknar behörighet att skriva till {testfil}: {e}")
    except OSError as e:
        av_reagerade(f"Filen kunde inte skrivas: {e}")
        return
    print(f"[*] Testfilen skapades: {testfil}")

    # 2. Ge antivirus tid att reagera
    print(f"[*] Väntar {VÄNTETID} sekunder på AV/EDR ...")
    time.sleep(VÄNTETID)

    # 3. Försök läsa filen igen. Ett fel betyder att den är borttagen eller blockerad.
    try:
        with open(testfil, "r", encoding="ascii") as f:
            fil_innehåll = f.read()
    except Exception as e:
        av_reagerade(f"Filen kunde inte läsas: {e}")
        return

    if fil_innehåll == eicar_str:
        print("[!] Filen finns kvar och är oförändrad: AV/EDR har INTE reagerat.")
        print("[!] Kontrollera att realtidsskyddet är på och att mappen inte är undantagen.")
    else:
        print("[!] Filen finns kvar, men innehållet har ändrats.")

    # Städa upp testfilen om antivirus inte gjorde det
    testfil.unlink(missing_ok=True)
    print("[*] Testfilen har tagits bort av skriptet.")


if __name__ == "__main__":
    main()
