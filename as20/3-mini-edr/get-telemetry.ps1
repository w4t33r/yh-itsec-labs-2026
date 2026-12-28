# Hämtar de senaste händelserna från Windows Defender-loggen
#   1116 = skadlig kod upptäckt
#   1117 = åtgärd utförd (t.ex. karantän eller borttagning)
#
# Användning:
#   .\get-telemetry.ps1                 visar de 4 senaste händelserna
#   .\get-telemetry.ps1 -MaxEvents 2    visar bara den senaste detektionen
#
# Filen är sparad som UTF-8 med BOM, annars visar Windows PowerShell 5.1 å, ä och ö fel.

param(
    [int]$MaxEvents = 4
)

$events = Get-WinEvent -FilterHashtable @{
    LogName = 'Microsoft-Windows-Windows Defender/Operational'
    Id      = 1116, 1117
} -MaxEvents $MaxEvents -ErrorAction SilentlyContinue

Write-Host "=== Windows Defender Telemetri (Event ID 1116 & 1117) ===" -ForegroundColor Cyan

if ($events) {
    $events | Format-List TimeCreated, Id, Message
} else {
    Write-Host "Inga logghändelser hittades. Kör 'python av-test.py' först!" -ForegroundColor Red
}
