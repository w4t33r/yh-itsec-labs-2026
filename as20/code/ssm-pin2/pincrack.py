
import hashlib

TARGET_HASH = "724fbb027396e86ab68c116ad40fb9b6ebba09fb"

def verify_pin(pin):
    md5_hash = hashlib.md5(pin.encode()).digest()
    sha1_hash = hashlib.sha1(md5_hash).hexdigest()
    return sha1_hash == TARGET_HASH

def main():
    for number in range(1_000_000):
        pin = f"{number:06d}"

        if verify_pin(pin):
            print(f"PIN found: {pin}")
            return

    print("PIN not found")

if __name__ == "__main__":
    main()

