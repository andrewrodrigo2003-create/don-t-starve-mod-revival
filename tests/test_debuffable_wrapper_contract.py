import re
from pathlib import Path
import unittest

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "dst-mods/metals_and_reforged/scripts/mod_main.lua"


class DebuffableWrapperContractTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_debuffable_post_init_is_registered_once(self):
        registrations = re.findall(r'AddComponentPostInit\(\s*"debuffable"', self.source)
        self.assertEqual(len(registrations), 1,
                         "duplicate debuffable post-init wrappers cause duplicate netvar updates")

    def test_add_and_remove_debuff_forward_original_returns(self):
        match = re.search(
            r'AddComponentPostInit\(\s*"debuffable",\s*function\(self\)(.*?)\n\s*end\s*\n\)',
            self.source,
            re.DOTALL,
        )
        self.assertIsNotNone(match, "debuffable wrapper block must remain discoverable")
        block = match.group(1)
        self.assertIn("return ar(self, m, ...)", block)
        self.assertIn("return as(self, m, ...)", block)
        self.assertNotIn("\n            ar(self, m, ...)", block)
        self.assertNotIn("\n            as(self, m, ...)", block)


if __name__ == "__main__":
    unittest.main()
