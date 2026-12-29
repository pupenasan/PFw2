"""Read a supplied PLCopen export and extract the declared common PFw2 baseline."""
import argparse
from datetime import datetime, timezone
import json
import xml.etree.ElementTree as ET

from library import (ROOT, NS, EXTERNAL_CALLS, EXTERNAL_TYPES, extract_selection,
                     xml_bytes, build, load_components, inventory, signature)


def verify_source(source):
    _, actual = load_components()
    source_groups = dict(zip(("dut", "pou", "gvl"), inventory(ET.parse(source).getroot())))
    checked = 0
    for kind, nodes in actual.items():
        for name, node in nodes.items():
            if name not in source_groups[kind] or signature(node) != signature(source_groups[kind][name]):
                raise ValueError(f"Source mismatch: {kind}/{name}")
            checked += 1
    return {"source_objects_matched": checked, "algorithm_changes": 0}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", required=True, help="Read-only source PLCopen XML")
    parser.add_argument("--verify-only", action="store_true", help="Compare the package with the supplied source")
    args = parser.parse_args()
    if args.verify_only:
        print(json.dumps(verify_source(args.source), indent=2))
    else:
        if (ROOT / "library.json").exists():
            raise SystemExit("Extraction already exists. Use build_library.py or --verify-only; do not overwrite source changes.")
        source = ET.parse(args.source).getroot()
        duts, pous, gvls = extract_selection(source)
        groups = {"dut": duts, "pou": pous, "gvl": gvls}
        for kind, nodes in groups.items():
            for name, node in nodes.items():
                target = ROOT / "src" / kind / f"{name}.xml"
                target.parent.mkdir(parents=True, exist_ok=True)
                target.write_bytes(xml_bytes(node))
        header = source.find("p:fileHeader", NS)
        manifest = {"name": "PFw2 Machine Expert common baseline", "version": "0.1.0",
                    "status": "extracted; IDE import and compilation unverified",
                    "created_at": datetime.now(timezone.utc).isoformat(timespec="seconds"),
                    "exporter": {key: header.get(key) for key in ("productName", "productVersion")},
                    "objects": {kind: list(nodes) for kind, nodes in groups.items()},
                    "external_types": EXTERNAL_TYPES, "external_calls": EXTERNAL_CALLS,
                    "excluded_placeholders": ["VARHMI_TO_PRM", "VARPRM_TO_HMI"],
                    "source_project_configuration_included": False}
        (ROOT / "library.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(json.dumps({**build(), **verify_source(args.source)}, indent=2))
