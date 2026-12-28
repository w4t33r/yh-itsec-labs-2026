#!/usr/bin/env python3
# Skapar 10 slumpmässiga lösenord med 11 siffror och skriver bara ut MD5-hasharna

import secrets
import hashlib

for _ in range(10):
    password = ''.join(str(secrets.randbelow(10)) for _ in range(11))
    password_hash = hashlib.md5(password.encode()).hexdigest()
    print(password_hash)
