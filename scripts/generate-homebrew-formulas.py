#!/usr/bin/env python3
"""Generate a Homebrew Formula from the exact source tar.gz for this run."""

import argparse
import hashlib
from pathlib import Path
import re

REPOSITORY = "leopard-gecko/rogue_3.4_jec"
TEMPLATE = Path(__file__).resolve().parent.parent / "homebrew/templates/rogue34.rb.in"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--tag", required=True, help="release tag, e.g. v004")
    parser.add_argument("--source", required=True, type=Path)
    parser.add_argument("--output-dir", required=True, type=Path)
    args = parser.parse_args()

    if not re.fullmatch(r"v[0-9]{3}", args.tag, flags=re.ASCII):
        parser.error("tag must be v followed by exactly three digits")
    number = args.tag[1:]
    expected_name = f"rogue_3.4_jec-{number}.tar.gz"
    if args.source.name != expected_name:
        parser.error(f"expected {expected_name}, got {args.source.name}")
    if not args.source.is_file() or not args.source.stat().st_size:
        parser.error("source archive is missing or empty")

    digest = hashlib.sha256()
    with args.source.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    url = f"https://github.com/{REPOSITORY}/releases/download/{args.tag}/{expected_name}"
    values = {
        "@SOURCE_URL@": url,
        "@VERSION@": f"3.4.{number}",
        "@SHA256@": digest.hexdigest(),
    }
    content = TEMPLATE.read_text(encoding="utf-8")
    for key, value in values.items():
        if content.count(key) != 1:
            raise ValueError(f"Expected one {key} in template")
        content = content.replace(key, value)
    if re.search(r"@[A-Z_]+@", content):
        raise ValueError("Unresolved Formula placeholder")

    args.output_dir.mkdir(parents=True, exist_ok=True)
    target = args.output_dir / "rogue34.rb"
    target.write_text(content, encoding="utf-8")
    print(f"Generated {target}")
    print(f"Source SHA-256: {digest.hexdigest()}")
    print("Publish the draft Release before updating homebrew-game.")


if __name__ == "__main__":
    main()
