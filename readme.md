# IT & Cybersecurity Specialist — Coursework

Labs, assignments and study notes from the **IT- och cybersäkerhetsspecialist** program at **Frans Schartaus Handelsinstitut**, Stockholm.

| | |
|---|---|
| **Program** | IT- och cybersäkerhetsspecialist (Higher Vocational Education, YH) |
| **Scope** | 400 YH credits, full-time, 4 terms |
| **Period** | Aug 2026 – May 2028 |
| **Includes** | LIA (workplace internship) |

## Repository structure

One folder per course, numbered in the order the courses were taken.

```
itsec-coursework/
├── 01-networking/           # Cisco NetAcad, switch configuration, L2 attacks
├── 02-security-governance/  # Swedish information security law and frameworks
├── 03-applied-scripting/    # Individual security script
└── ...
```

## Courses

| # | Course | Term | Topics | Status |
|---|--------|------|--------|--------|
| 01 | [Networking](01-networking/) | 1 | Cisco switch configuration, OSI layer 2 attacks and defenses (Cisco + Kali Linux) | In progress |
| 02 | [Security governance & law](02-security-governance/) | 1 | Cybersäkerhetslagen, MSB / NCSC / FRA, the Swedish legislative process | In progress |
| 03 | [Applied scripting](03-applied-scripting/) | 1 | Individual security script | In progress |
| 04 | *TBA* | 2 | | Planned |

Labs marked **(Team9)** were done as group work.

## Related projects

Projects that grew out of the program but live in their own repositories:

- *coming soon*

## Disclaimer

All offensive exercises in this repository were performed in an isolated lab environment, on equipment provided for the course. Do not run any of this against systems you do not own or have written permission to test.

## Author

**v4n1ty** · vk.infosec@protonmail.com

## 🏴 Pwned (Övning 2)

Alla 10 MD5-hashar i `as20/2-mini-hash/my_passwords.txt` knäcktes med Hashcat och
en mask-attack mot 11-siffriga numeriska lösenord. Recovered: 10/10 på
drygt 27 minuter.

![Pwned](as20/2-mini-hash/pwned.png)

> All 10 password hashes cracked in under 30 minutes using a mask attack
> (`?d` × 11) in Hashcat! Try harder next time. 🔓
