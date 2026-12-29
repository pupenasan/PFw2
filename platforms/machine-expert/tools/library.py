"""Build PFw2 imports and reading views from native component XML. Stdlib only."""
from __future__ import annotations

import copy
import hashlib
import json
from pathlib import Path
import re
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PLC = "http://www.plcopen.org/xml/tc6_0200"
HTML = "http://www.w3.org/1999/xhtml"
VENDOR = "http://www.3s-software.com/plcopenxml/"
NS = {"p": PLC, "h": HTML}
ET.register_namespace("", PLC)
ET.register_namespace("html", HTML)

SEEDS = """PLCFN TQMS DIFN DQFN AIFN AQFN WIFN WQFN DWIFN
SCALEIN SCALEOUT A_FLTR ANALOG_ALARM ANVAR_FORCE_FROM_HMI VARSTA_TO_HMI
EQCMD_TO_VAR VAR_TO_EQSTAIO EQALM_ACK EQ_TO_PLCSTAT MachEngFN
F_EQBUF_HASH F_HASH_ADD_DWORD""".split()
BASE_TYPES = """PLC_CFG PLC_HMI PLC_STA PLC_ALM1 PLS MACHCORE EQ_STA
EQ_CMD EQ_ALM EQ_BUF VARHMI""".split()
EXTERNAL_TYPES = ["BLINK", "CmpIecTask.Task_Info2", "RTC", "RTS_IEC_RESULT", "SYSTIMEDATE"]
EXTERNAL_CALLS = ["IecTaskGetCurrent", "IecTaskGetInfo3", "SysTimeRtcConvertUtcToDate", "SysTimeRtcGet"]
STANDARD_CALLS = set("""ABS ADR BOOL_TO_REAL DINT_TO_UDINT DINT_TO_UINT
DWORD_TO_UDINT DWORD_TO_UINT INT_TO_BCD INT_TO_REAL INT_TO_UINT REAL_TO_DINT
REAL_TO_INT REAL_TO_UINT SHL SHR UDINT_TO_DWORD UDINT_TO_REAL UINT_TO_INT
UINT_TO_REAL UINT_TO_UDINT UINT_TO_WORD WORD_TO_UINT""".split())
KEYWORDS = {"IF", "AND", "OR", "NOT", "CASE", "WHILE", "UNTIL", "RETURN"}


def q(name: str) -> str:
    return f"{{{PLC}}}{name}"


def xml_bytes(node: ET.Element) -> bytes:
    # Retain text (including ST comments); only the copied root's tail is discarded.
    node = copy.deepcopy(node)
    node.tail = None
    return ET.tostring(node, encoding="utf-8", xml_declaration=True) + b"\n"


def signature(node: ET.Element):
    """Ignore XML layout whitespace, retain executable/declaration text and attributes."""
    return (node.tag, sorted(node.attrib.items()),
            node.text if node.text and node.text.strip() else "",
            [signature(child) for child in node])


def declaration(node: ET.Element) -> str:
    path = f"./p:addData/p:data[@name='{VENDOR}interfaceasplaintext']/p:InterfaceAsPlainText/h:xhtml"
    text = node.find(path, NS)
    if text is None or not text.text:
        raise ValueError(f"Missing native text declaration: {node.get('name')}")
    return text.text.rstrip()


def body(node: ET.Element) -> str:
    text = node.find("./p:body/p:ST/h:xhtml", NS)
    if text is None:
        raise ValueError(f"Unsupported/missing ST body: {node.get('name')}")
    return (text.text or "").rstrip()


def code_only(text: str) -> str:
    """Remove IEC comments and quoted strings, including nested block comments."""
    parts = []
    pos, depth = 0, 0
    while pos < len(text):
        if text.startswith("(*", pos):
            depth += 1
            parts.append(" ")
            pos += 2
        elif depth and text.startswith("*)", pos):
            depth -= 1
            pos += 2
        elif depth:
            pos += 1
        elif text.startswith("//", pos):
            end = text.find("\n", pos)
            pos = len(text) if end < 0 else end
            parts.append(" ")
        elif text[pos] in "'\"":
            quote = text[pos]
            pos += 1
            while pos < len(text):
                if text[pos] == "$":
                    pos += 2
                elif text[pos] == quote:
                    if pos + 1 < len(text) and text[pos + 1] == quote:
                        pos += 2
                    else:
                        pos += 1
                        break
                else:
                    pos += 1
            parts.append(" ")
        else:
            parts.append(text[pos])
            pos += 1
    if depth:
        raise ValueError("Unclosed ST block comment")
    return "".join(parts)


def native_globals(project: ET.Element) -> dict[str, ET.Element]:
    return {x.get("name"): x for x in project.findall("./p:addData/p:data/p:globalVars", NS)}


def inventory(project: ET.Element):
    duts = {x.get("name"): x for x in project.findall("./p:types/p:dataTypes/p:dataType", NS)}
    pous = {x.get("name"): x for x in project.findall("./p:types/p:pous/p:pou", NS)}
    return duts, pous, native_globals(project)


def dependency_order(items: dict[str, ET.Element]) -> list[str]:
    result, visiting, done = [], set(), set()
    def visit(name):
        if name in done:
            return
        if name in visiting:
            raise ValueError(f"Cyclic DUT dependency: {name}")
        visiting.add(name)
        refs = {x.get("name") for x in items[name].findall(".//p:derived", NS)}
        for dep in sorted(refs & items.keys()):
            visit(dep)
        visiting.remove(name)
        done.add(name)
        result.append(name)
    for name in sorted(items):
        visit(name)
    return result


def extract_selection(project: ET.Element):
    all_duts, all_pous, gvls = inventory(project)
    selected, duts = set(SEEDS), set(BASE_TYPES)
    if not selected <= all_pous.keys() or not duts <= all_duts.keys() or "SYS" not in gvls:
        raise ValueError("Source lacks required PFw2 objects")
    while True:
        before = (len(selected), len(duts))
        for name in list(selected):
            node = all_pous[name]
            tokens = set(re.findall(r"\b[A-Za-z_][A-Za-z_0-9]*\b",
                                    code_only(declaration(node) + "\n" + body(node))))
            tokens.update(x.get("name") for x in node.findall(".//p:derived", NS))
            selected.update(tokens & all_pous.keys())
            duts.update(tokens & all_duts.keys())
        for node in [all_duts[n] for n in duts] + [gvls["SYS"]]:
            refs = {x.get("name") for x in node.findall(".//p:derived", NS)}
            duts.update(refs & all_duts.keys())
            selected.update(refs & all_pous.keys())
        if before == (len(selected), len(duts)):
            break
    return ({n: all_duts[n] for n in dependency_order({n: all_duts[n] for n in duts})},
            {n: all_pous[n] for n in sorted(selected)}, {"SYS": gvls["SYS"]})


def load_components(root: Path = ROOT):
    manifest = json.loads((root / "library.json").read_text(encoding="utf-8"))
    groups = {}
    for kind in ("dut", "pou", "gvl"):
        groups[kind] = {}
        for name in manifest["objects"][kind]:
            node = ET.parse(root / "src" / kind / f"{name}.xml").getroot()
            if node.get("name") != name:
                raise ValueError(f"Component name mismatch: {kind}/{name}")
            groups[kind][name] = node
    return manifest, groups


def validate(manifest, groups):
    names = set(groups["dut"]) | set(groups["pou"])
    external_types, external_calls, global_refs = set(), set(), set()
    for kind, nodes in groups.items():
        for name, node in nodes.items():
            text = declaration(node)
            structured = [x.get("name") for x in node.findall("./p:baseType/p:struct/p:variable", NS)]
            if structured:
                parsed = re.findall(r"^\s*([A-Za-z_][A-Za-z_0-9]*)\s*:", code_only(text), re.M)
                parsed = [n for n in parsed if n != name]
                if parsed != structured:
                    raise ValueError(f"DUT XML/text field-order mismatch: {name}")
            for ref in node.findall(".//p:derived", NS):
                if ref.get("name") not in names:
                    external_types.add(ref.get("name"))
            if kind != "pou":
                continue
            code = code_only(body(node))
            calls = set(re.findall(r"\b([A-Za-z_][A-Za-z_0-9]*)\s*\(", code))
            locals_ = {v.get("name") for v in node.findall("./p:interface/*/p:variable", NS)}
            external_calls.update(calls - names - locals_ - STANDARD_CALLS - KEYWORDS)
            global_refs.update(re.findall(r"\bSYS\.([A-Za-z_][A-Za-z_0-9]*)", code, re.I))
    if external_types != set(manifest["external_types"]):
        raise ValueError(f"Unaccounted external types: {sorted(external_types)}")
    if external_calls != set(manifest["external_calls"]):
        raise ValueError(f"Unaccounted external calls: {sorted(external_calls)}")
    sys_vars = {v.get("name").lower() for v in groups["gvl"]["SYS"].findall("p:variable", NS)}
    if {s.lower() for s in global_refs} - sys_vars:
        raise ValueError("SYS references not supplied by SYS GVL")
    return {"external_types": sorted(external_types), "external_calls": sorted(external_calls),
            "global_references": sorted(set(n.upper() for n in global_refs))}


def assemble(manifest, groups):
    project = ET.Element(q("project"))
    ET.SubElement(project, q("fileHeader"), companyName="PFw2",
                  productName=manifest["exporter"]["productName"],
                  productVersion=manifest["exporter"]["productVersion"],
                  creationDateTime=manifest["created_at"])
    content = ET.SubElement(project, q("contentHeader"), name="PFw2_MachineExpert",
                            version=manifest["version"], modificationDateTime=manifest["created_at"])
    coords = ET.SubElement(content, q("coordinateInfo"))
    for language in ("fbd", "ld", "sfc"):
        ET.SubElement(ET.SubElement(coords, q(language)), q("scaling"), x="1", y="1")
    types = ET.SubElement(project, q("types"))
    duts = ET.SubElement(types, q("dataTypes"))
    for name in dependency_order(groups["dut"]):
        duts.append(copy.deepcopy(groups["dut"][name]))
    pous = ET.SubElement(types, q("pous"))
    for node in groups["pou"].values():
        pous.append(copy.deepcopy(node))
    ET.SubElement(ET.SubElement(project, q("instances")), q("configurations"))
    extra = ET.SubElement(project, q("addData"))
    for node in groups["gvl"].values():
        item = ET.SubElement(extra, q("data"), name=VENDOR + "globalvars", handleUnknown="implementation")
        item.append(copy.deepcopy(node))
    return project


def reading_view(kind, node):
    name = node.get("name")
    text = (f"(* PFw2 Machine Expert: {name}\n"
            f"   Generated reading view of src/{kind}/{name}.xml; do not edit independently.\n"
            "   Copyright (c) 2017 Oleksandr Pupena. MIT License: repository LICENSE.txt. *)\n\n"
            + declaration(node) + "\n")
    if kind == "pou":
        ending = {"function": "END_FUNCTION", "functionBlock": "END_FUNCTION_BLOCK", "program": "END_PROGRAM"}
        text += "\n(* Implementation *)\n" + body(node) + "\n" + ending[node.get("pouType")] + "\n"
    return text


def outputs(manifest, groups):
    validate(manifest, groups)
    result = {"import/pfw2-machine-expert.xml": xml_bytes(assemble(manifest, groups))}
    combined = []
    for kind in ("dut", "pou", "gvl"):
        for name, node in groups[kind].items():
            text = reading_view(kind, node)
            result[f"src/{kind}/{name}.st"] = text.encode("utf-8")
            combined.append(text)
    result["src/library.st"] = "\n\n".join(combined).encode("utf-8")
    for language in ("uk", "en"):
        uk = language == "uk"
        title = "Код і структури бібліотеки Machine Expert" if uk else "Machine Expert library code and structures"
        intro = ("XML-фрагменти є редагованими джерелами. ST — похідні повні тексти для читання без IDE; "
                 "декларації, коментарі й алгоритми збережено. Збірка формує також один файл "
                 if uk else "XML fragments are editable sources. ST files are derived complete reading views without an IDE; "
                 "declarations, comments and algorithms are preserved. The build also produces one file ")
        lines = [f"# {title}", "", "[English](README_EN.md) | [Українська](README.md)", "",
                 intro + "[library.st](library.st).", "",
                 ("Не імпортуйте ST-вигляди замість нативного XML. " if uk else "Do not import reading views in place of native XML. ")
                 + ("[Порядок збірки та імпорту](../library_uk.md)." if uk else "[Build and import instructions](../library_en.md)."), ""]
        labels = [("dut", "Структури й типи даних", "Data types"),
                  ("pou", "Програмні компоненти", "Program components"),
                  ("gvl", "Глобальний контекст", "Global context")]
        for number, (kind, ua, en) in enumerate(labels, 1):
            label = ua if uk else en
            lines += [f"## {label}", "", f"{'Таблиця' if uk else 'Table'} {number}. {label}", "",
                      "| Object | ST | XML |", "| --- | --- | --- |"]
            for name in groups[kind]:
                lines.append(f"| `{name}` | [{name}.st]({kind}/{name}.st) | [{name}.xml]({kind}/{name}.xml) |")
            lines.append("")
        result["src/README.md" if uk else "src/README_EN.md"] = ("\n".join(lines) + "\n").encode("utf-8")
    return result


def build(root: Path = ROOT, check=False):
    manifest, groups = load_components(root)
    expected = outputs(manifest, groups)
    stale = []
    for name, data in expected.items():
        p = root / name
        if not p.exists() or p.read_bytes() != data:
            stale.append(name)
            if not check:
                p.parent.mkdir(parents=True, exist_ok=True)
                p.write_bytes(data)
    if check and stale:
        raise ValueError("Generated files out of date: " + ", ".join(stale))
    return {"dut": len(groups["dut"]), "pou": len(groups["pou"]),
            "gvl": len(groups["gvl"]), "derived_files": len(expected),
            "import_sha256": hashlib.sha256(expected["import/pfw2-machine-expert.xml"]).hexdigest(),
            **validate(manifest, groups)}
