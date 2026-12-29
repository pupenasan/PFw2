"""Offline integrity tests for extraction, dependency closure and generated views."""
import copy
from pathlib import Path
import sys
import unittest
import xml.etree.ElementTree as ET

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import library


class LibraryIntegrityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.manifest, cls.groups = library.load_components()

    def test_whole_import_has_declared_objects_and_no_plant_configuration(self):
        project = ET.parse(library.ROOT / "import/pfw2-machine-expert.xml").getroot()
        actual = library.inventory(project)
        for kind, objects in zip(("dut", "pou", "gvl"), actual):
            self.assertEqual(set(objects), set(self.manifest["objects"][kind]))
        self.assertEqual(project.findall("./p:instances/p:configurations/*", library.NS), [])
        self.assertEqual(project.find("p:contentHeader", library.NS).get("name"), "PFw2_MachineExpert")

    def test_import_preserves_all_native_component_content(self):
        project = ET.parse(library.ROOT / "import/pfw2-machine-expert.xml").getroot()
        actual = dict(zip(("dut", "pou", "gvl"), library.inventory(project)))
        for kind, objects in self.groups.items():
            for name, node in objects.items():
                with self.subTest(kind=kind, name=name):
                    self.assertEqual(library.signature(node), library.signature(actual[kind][name]))

    def test_all_generated_outputs_are_current(self):
        library.build(check=True)

    def test_reading_views_include_native_declaration_and_body(self):
        endings = {"function": "END_FUNCTION", "functionBlock": "END_FUNCTION_BLOCK", "program": "END_PROGRAM"}
        for kind, objects in self.groups.items():
            for name, node in objects.items():
                text = (library.ROOT / "src" / kind / f"{name}.st").read_text(encoding="utf-8")
                with self.subTest(kind=kind, name=name):
                    self.assertIn(library.declaration(node), text)
                    if kind == "pou":
                        self.assertIn(library.body(node), text)
                        self.assertTrue(text.rstrip().endswith(endings[node.get("pouType")]))

    def test_missing_called_helper_is_rejected(self):
        broken = copy.deepcopy(self.groups)
        del broken["pou"]["SetBitDWord"]
        with self.assertRaisesRegex(ValueError, "external calls"):
            library.validate(self.manifest, broken)

    def test_missing_dut_dependency_is_rejected(self):
        broken = copy.deepcopy(self.groups)
        del broken["dut"]["VAR_PRM"]
        with self.assertRaisesRegex(ValueError, "external types"):
            library.validate(self.manifest, broken)

    def test_missing_global_context_is_rejected(self):
        broken = copy.deepcopy(self.groups)
        node = broken["gvl"]["SYS"]
        node.remove(node.find("p:variable[@name='PLCCFG']", library.NS))
        with self.assertRaisesRegex(ValueError, "SYS references"):
            library.validate(self.manifest, broken)

    def test_dut_field_order_drift_is_rejected(self):
        broken = copy.deepcopy(self.groups)
        fields = broken["dut"]["MACHCORE"].find("p:baseType/p:struct", library.NS)
        fields[0], fields[1] = fields[1], fields[0]
        with self.assertRaisesRegex(ValueError, "field-order mismatch"):
            library.validate(self.manifest, broken)

    def test_comments_and_strings_do_not_create_dependencies(self):
        text = """(* nested (* HiddenFB() *) comment *)
        // TOGGLE (not a call)
        value := 'FakeFB()'; other := 'can$'t FakeFB()';
        ActualFB();"""
        code = library.code_only(text)
        self.assertIn("ActualFB()", code)
        for name in ("HiddenFB", "TOGGLE", "FakeFB"):
            self.assertNotIn(name, code)
        # TOGGLE in the baseline EQCMD_TO_VAR is a comment, not a library call.
        self.assertNotIn("TOGGLE", library.code_only(library.body(self.groups["pou"]["EQCMD_TO_VAR"])))

    def test_dependency_order_places_member_types_first(self):
        order = library.dependency_order(self.groups["dut"])
        for name, node in self.groups["dut"].items():
            for ref in node.findall(".//p:derived", library.NS):
                if ref.get("name") in order:
                    self.assertLess(order.index(ref.get("name")), order.index(name))


if __name__ == "__main__":
    unittest.main()
