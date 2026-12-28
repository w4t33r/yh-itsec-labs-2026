# Övning 3: AV/EDR malware test i Windows-miljö

Övningen testar om antivirus reagerar på en känd signatur. Skriptet skapar
[EICAR-testfilen](https://www.eicar.org/), som är helt ofarlig men som alla
antivirusprogram ska upptäcka. Sedan hämtas händelserna från Windows
Defenders logg som bevis.

## Resultat

| Fråga | Svar |
|---|---|
| Hotnamn | `Virus:DOS/EICAR_Test_File` |
| Upptäckt (Event ID 1116) | realtidsskyddet hittade filen när den skrevs |
| Åtgärd (Event ID 1117) | Karantän, åtgärden slutfördes utan fel |
| Kunde skriptet läsa filen efter 3 sekunder? | Nej, Defender blockerade den |

Event 1117 kom cirka 14 sekunder efter 1116. Vänta därför en stund innan du
kör `get-telemetry.ps1`.

SHA-256 för signaturen:
[`275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f`](https://www.virustotal.com/gui/file/275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f)

![Skärmdump av testet](dump.png)

## Filer

| Fil | Beskrivning |
|---|---|
| `av-test.py` | kontrollerar OS, beräknar SHA-256, skapar testfilen och kontrollerar om AV reagerar |
| `get-telemetry.ps1` | hämtar Event ID 1116 och 1117 från Defender-loggen |
| `vt-lookup.py` | bonus 1: slår upp en SHA-256 i VirusTotal |
| [`malware-scan.yml`](../../.github/workflows/malware-scan.yml) | bonus 2: ClamAV-kontroll i GitHub Actions |

## Så kör du skripten

Krav: Windows, Python 3 och ett aktivt antivirus. Kör i PowerShell:

```powershell
python av-test.py
.\get-telemetry.ps1 -MaxEvents 2
```

Testfilen skapas i mappen Hämtade filer. En annan mapp kan anges:
`python av-test.py C:\Test`. Om antivirus inte reagerar tar skriptet själv bort
filen.

Om PowerShell blockerar skriptet:

```powershell
powershell -ExecutionPolicy Bypass -File .\get-telemetry.ps1
```

## Bonus 1: VirusTotal

Skapa ett gratis konto på VirusTotal och kopiera API-nyckeln. Gör sedan en kopia
av `.env-example` som heter `.env`, och byt ut exempeltexten mot din nyckel:

```powershell
Copy-Item .env-example .env
notepad .env
```

`.env` finns i `.gitignore` och laddas aldrig upp till GitHub. Miljövariabeln
`VT_API_KEY` fungerar också och används i första hand.

```powershell
python vt-lookup.py 275a021bbfb6489e54d471899f7db9d1663fc695ec2fe2a2c4538aabf651fd0f
```

Skriptet kontrollerar att hashen är giltig och visar hur många motorer som
flaggar filen. Det hanterar även felkoderna 401, 403, 404 och 429. Ett
gratiskonto får göra högst 4 anrop per minut.

## Bonus 2: GitHub Actions

`malware-scan.yml` söker igenom repot med ClamAV vid varje push och pull request
till `main`. Vid träff avslutas `clamscan` med felkod 1 och jobbet misslyckas.
`av-test.py` ger ingen träff, eftersom signaturen måste stå först i en fil för
att räknas som EICAR-testfilen.

## Varning

Kör inte testet i en produktionsmiljö. Filen är ofarlig, men den skapar riktiga
larm hos t.ex. en SOC.
