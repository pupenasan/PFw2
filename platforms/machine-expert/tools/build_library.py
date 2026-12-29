"""Rebuild/check whole import and all textual views without a source-plant export."""
import argparse
import json
from library import build

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Check only; do not write files")
    args = parser.parse_args()
    print(json.dumps(build(check=args.check), ensure_ascii=True, indent=2))
