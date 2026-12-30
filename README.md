# IT & Cybersecurity Specialist — Coursework

Labs, assignments and study notes from the **IT- och cybersäkerhetsspecialist** program at **Frans Schartaus Handelsinstitut**, Stockholm.

| | |
|---|---|
| **Program** | IT- och cybersäkerhetsspecialist (Higher Vocational Education, YH) |
| **Scope** | 400 YH credits, full-time, 4 terms |
| **Period** | Aug 2026 – May 2028 |
| **Includes** | LIA (workplace internship) |

## Repository structure

One folder per course. Applied scripting (`as20`) is the only course published here so far.

```
yh-itsec-labs-2026/
└── as20/                # Applied scripting
    ├── 1-mini-linux/    # Exercise 0 and 1: system information script
    ├── 2-mini-hash/     # Exercise 2: MD5 cracking with Hashcat
    └── 3-mini-edr/      # Exercise 3: antivirus test on Windows
```

## Applied scripting exercises

| Exercise | Scripts | What they do |
|---|---|---|
| [0 and 1: Linux recon](as20/1-mini-linux/) | `script.sh` | Collects information about a Linux system and possible weaknesses |
| [2: MD5 hash cracker](as20/2-mini-hash/) | `safe-hash.py`, `crack-hash.sh` | Generates MD5 hashes and cracks them with a mask attack |
| [2, bonus 1: SSM-PIN2](as20/2-mini-hash/ssm-pin2/) | `pincrack.py` | Recovers a six-digit PIN from a nested hash |
| [2, bonus 2: yescrypt](as20/2-mini-hash/) | `crack-shadow.sh` | Dictionary attack on `/etc/shadow` hashes with John the Ripper |
| [3: AV/EDR test](as20/3-mini-edr/) | `av-test.py`, `get-telemetry.ps1` | Tests Windows Defender with the EICAR file and reads its log |
| [3, bonus 1: VirusTotal](as20/3-mini-edr/) | `vt-lookup.py` | Looks up a SHA-256 hash with the VirusTotal API |
| [3, bonus 2: CI pipeline](.github/workflows/malware-scan.yml) | `malware-scan.yml` | Scans every pull request with ClamAV |
| [Level 3: AI dev environment](https://github.com/w4t33r/ai-mini-linux) | `script.sh`, `opencode.json`, `AGENTS.md` | Separate repo for Linux recon with OpenCode permissions, custom agent, skills, and ShellCheck CI |

## Courses

| # | Course | Term | Topics | Status |
|---|--------|------|--------|--------|
| 01 | Networking | 1 | Cisco switch configuration, OSI layer 2 attacks and defenses (Cisco + Kali Linux) | In progress |
| 02 | Security governance & law | 1 | Cybersäkerhetslagen, MSB / NCSC / FRA, the Swedish legislative process | In progress |
| 03 | [Applied scripting](as20/) | 1 | Individual security script | In progress |
| 04 | *TBA* | 2 | | Planned |

Labs marked **(Team9)** were done as group work.

## Related projects

Projects that grew out of the program but live in their own repositories:

- *coming soon*

## Disclaimer

All offensive exercises in this repository were performed in an isolated lab environment, on equipment provided for the course. Do not run any of this against systems you do not own or have written permission to test.

## Author

**v4n1ty** · vk.infosec@protonmail.com
