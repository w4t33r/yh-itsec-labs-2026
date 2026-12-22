# Bonus 1 — SSM-PIN2

## Overview

The objective of this bonus exercise was to recover a six-digit PIN using the provided hash verification logic.

The challenge used a nested hashing algorithm:

1. MD5 was applied to the PIN.
2. SHA-1 was applied to the binary MD5 digest.
3. The resulting SHA-1 hash was compared with the provided target hash.
## Hash Information

- **Input:** Six-digit numeric PIN
- **Hash algorithm:** SHA1(MD5(PIN))
- **Target hash:** `724fbb027396e86ab68c116ad40fb9b6ebba09fb`
- **Search space:** `000000–999999`

## Method

A Python script (`pincrack.py`) was created to perform a local brute-force search.

The script:
- Generates all possible six-digit PINs, including leading zeros.
- Calculates MD5 for each candidate.
- Calculates SHA-1 using the binary MD5 digest.
- Compares the result with the target hash.
- Prints the matching PIN when found.

All calculations were performed locally. No automated requests were sent to the challenge server.

## Result

<badge color="success">Completed</badge>

- The correct PIN was successfully recovered.
- The challenge flag was obtained.
- The flag is stored locally and is not included in this repository.

## Security Notes

- The recovered flag is intentionally excluded from this repository.
- Private flag files are ignored using `.gitignore`.
- Brute-force testing was performed locally.
- The exercise demonstrates the risks of short numeric PINs and predictable search spaces.

## Files

- `crack-pin.py` — Python brute-force script.
- `README.md` — Exercise documentation.

