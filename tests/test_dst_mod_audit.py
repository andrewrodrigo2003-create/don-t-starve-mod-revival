import importlib.util
import tempfile
import unittest
import zipfile
from pathlib import Path

MODULE_PATH = Path(__file__).resolve().parents[1] / "tools" / "dst_mod_audit.py"
SPEC = importlib.util.spec_from_file_location("dst_mod_audit", MODULE_PATH)
MODULE = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(MODULE)

class DstModAuditTests(unittest.TestCase):
    def test_directory_inventory_and_api_signals(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(
                "AddPrefabPostInit('lucy', function(inst)\n"
                "    inst.components.aoespell:SetSpellFn(fn)\n"
                "end)\n",
                encoding="utf-8",
            )
            report = MODULE.audit(root)
            self.assertEqual(report["file_count"], 1)
            self.assertEqual(report["lua_file_count"], 1)
            categories = {s["category"] for s in report["signals"]}
            self.assertIn("spell_api", categories)
            self.assertIn("prefab_component_hooks", categories)
            self.assertFalse(report["executed_scanned_code"])

    def test_zip_is_read_without_extracting(self):
        with tempfile.TemporaryDirectory() as tmp:
            archive = Path(tmp) / "sample.zip"
            with zipfile.ZipFile(archive, "w") as zf:
                zf.writestr("scripts/modmain.lua", "SetAltAttack(function() end)\n")
                zf.writestr("../outside.lua", "os.execute('not-run')\n")
            report = MODULE.audit(archive)
            self.assertEqual(report["file_count"], 1)
            self.assertTrue(any(s["category"] == "weapon_projectile_hooks" for s in report["signals"]))
            self.assertTrue(any("unsafe archive path" in e["error"] for e in report["read_errors"]))

    def test_directory_symlink_is_skipped(self):
        with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as outside:
            root = Path(tmp)
            secret = Path(outside) / "outside.lua"
            secret.write_text("os.execute('must not be read')", encoding="utf-8")
            link = root / "linked.lua"
            link.symlink_to(secret)
            report = MODULE.audit(root)
            self.assertEqual(report["file_count"], 0)
            self.assertTrue(any(e["error"] == "symbolic link skipped" for e in report["read_errors"]))

    def test_zip_oversized_entry_is_skipped_before_read(self):
        with tempfile.TemporaryDirectory() as tmp:
            archive = Path(tmp) / "oversized.zip"
            with zipfile.ZipFile(archive, "w", compression=zipfile.ZIP_DEFLATED) as zf:
                # Highly compressible data exercises the ratio guard without extraction.
                zf.writestr("large.lua", b" " * (MODULE.MAX_ZIP_COMPRESSION_RATIO * 1024))
            report = MODULE.audit(archive)
            self.assertEqual(report["file_count"], 0)
            self.assertTrue(any("compression-ratio" in e["error"] for e in report["read_errors"]))

    def test_non_lua_text_is_scanned_and_hash_is_stable(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modinfo.lua").write_text("name = 'Example'\n", encoding="utf-8")
            report1 = MODULE.audit(root)
            report2 = MODULE.audit(root)
            self.assertEqual(report1["files"][0]["sha256"], report2["files"][0]["sha256"])


    def test_cross_mod_global_override_is_reported(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for mod in ("workshop-alpha", "workshop-beta"):
                folder = root / mod
                folder.mkdir()
                (folder / "modmain.lua").write_text(
                    "GLOBAL.DAMAGETYPES = {}\n", encoding="utf-8"
                )
            report = MODULE.audit(root)
            conflicts = report["potential_cross_mod_conflicts"]
            self.assertTrue(any(
                c["kind"] == "global_assignment"
                and c["target"] == "DAMAGETYPES"
                and c["severity"] == "high"
                and set(c["mods"]) == {"workshop-alpha", "workshop-beta"}
                for c in conflicts
            ))

    def test_duplicate_stategraph_handler_is_reported(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for mod in ("character-one", "combat-overhaul"):
                folder = root / mod
                folder.mkdir()
                (folder / "modmain.lua").write_text(
                    "AddStategraphActionHandler('wilson', ActionHandler(ACTIONS.ATTACK, 'attack'))\n",
                    encoding="utf-8",
                )
            report = MODULE.audit(root)
            self.assertTrue(any(
                c["kind"] == "stategraph_action_handler"
                and c["target"] == "wilson::ATTACK"
                and c["severity"] == "high"
                for c in report["potential_cross_mod_conflicts"]
            ))

    def test_component_postinit_overlap_is_informational(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            for mod in ("mod-a", "mod-b"):
                folder = root / mod
                folder.mkdir()
                (folder / "modmain.lua").write_text(
                    "AddComponentPostInit('combat', function(self) end)\n",
                    encoding="utf-8",
                )
            report = MODULE.audit(root)
            self.assertTrue(any(
                c["kind"] == "component_postinit"
                and c["target"] == "combat"
                and c["severity"] == "informational"
                for c in report["potential_cross_mod_conflicts"]
            ))



    def test_modinfo_priority_and_dependencies_are_reported(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            definitions = {
                "workshop-alpha": ('name = "Alpha"\npriority = 40\nmod_dependencies = {"workshop-base"}\n'),
                "workshop-beta": ('name = "Beta"\npriority = -5\n'),
            }
            for mod, modinfo in definitions.items():
                folder = root / mod
                folder.mkdir()
                (folder / "modinfo.lua").write_text(modinfo, encoding="utf-8")
                (folder / "modmain.lua").write_text("GLOBAL.DAMAGETYPES = {}\n", encoding="utf-8")
            report = MODULE.audit(root)
            metadata = {item["mod_id"]: item for item in report["mod_metadata"]}
            self.assertEqual(metadata["workshop-alpha"]["name"], "Alpha")
            self.assertEqual(metadata["workshop-alpha"]["priority"], 40)
            self.assertEqual(metadata["workshop-alpha"]["mod_dependencies"], ["workshop-base"])
            conflict = next(
                c for c in report["potential_cross_mod_conflicts"]
                if c["kind"] == "global_assignment"
            )
            self.assertEqual(conflict["mod_details"]["workshop-beta"]["priority"], -5)

    def test_single_mod_zip_does_not_report_own_files_as_cross_mod(self):
        with tempfile.TemporaryDirectory() as tmp:
            archive = Path(tmp) / "single-mod.zip"
            with zipfile.ZipFile(archive, "w") as zf:
                zf.writestr("modmain.lua", "GLOBAL.DAMAGETYPES = {}\n")
                zf.writestr("scripts/extra.lua", "GLOBAL.DAMAGETYPES = {}\n")
            report = MODULE.audit(archive)
            self.assertEqual(report["potential_cross_mod_conflicts"], [])

    def test_lua_comments_do_not_create_conflict_candidates(self):
        source = "-- AddComponentPostInit('combat', fn)\n"
        source += "AddPrefabPostInit('lucy', fn) -- GLOBAL.DAMAGETYPES = {}\n"
        found = MODULE.extract_registration_candidates("modmain.lua", source)
        self.assertEqual([(x["kind"], x["target"]) for x in found], [("prefab_postinit", "lucy")])


    def test_lua_long_bracket_strings_do_not_create_hook_candidates(self):
        source = (
            'local documentation = [=[\n'
            "AddAction('fake_action') -- this is string content\n"
            "AddComponentPostInit('fake_component', fn)\n"
            "]=]\n"
            "AddAction('real_action')\n"
        )
        found = MODULE.extract_registration_candidates("modmain.lua", source)
        self.assertEqual(
            [(item["kind"], item["target"]) for item in found],
            [("action_definition", "real_action")],
        )

    def test_lua_long_bracket_strings_support_equals_levels(self):
        source = 'local text = [==[ -- AddAction("fake") ]==]\nAddAction("real")'
        found = MODULE.extract_registration_candidates("modmain.lua", source)
        self.assertEqual([item["target"] for item in found], ["real"])


    def test_lua_signal_scan_ignores_comments_and_strings_preserving_original_evidence(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            source = (
                "-- debug.getregistry() is documentation only\n"
                "local short = 'debug.getregistry()'\n"
                'local quoted = "debug.getregistry()"\n'
                "local long = [=[\n"
                "debug.getregistry()\n"
                "AddPrefabPostInit('fake', fn)\n"
                "]=]\n"
                "--[==[\n"
                "debug.getregistry()\n"
                "AddPrefabPostInit('fake_block', fn)\n"
                "]==]\n"
                "debug.getregistry() -- trailing comment: debug.getregistry()\n"
            )
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
            matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
            self.assertEqual(len(matches), 1)
            self.assertEqual(matches[0]["line"], 12)
            self.assertEqual(matches[0]["snippet"], "debug.getregistry() -- trailing comment: debug.getregistry()")
            self.assertEqual(matches[0]["evidence"], matches[0]["snippet"])
            self.assertEqual(matches[0]["rule"], "dynamic_code_or_debug")
            self.assertEqual(matches[0]["confidence"], "low")
            self.assertEqual(matches[0]["estimated_severity"], "context_dependent")
            self.assertEqual(matches[0]["evidence_type"], "textual_indicator")
            self.assertTrue(matches[0]["limitations"])
            self.assertEqual(report["schema"], "dst-mod-audit/v1")

    def test_lua_mask_preserves_offsets_and_executable_code_after_literals(self):
        source = (
            "-- comment with fake debug.getregistry()\n"
            "local a = 'escaped quote: \\' and fake debug.getregistry()'\n"
            "local b = [==[ long string with DoPeriodicTask(1, fn) ]==]\n"
            "debug.getregistry()\n"
        )
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\n"), source.count("\n"))
        self.assertIn("debug.getregistry()", masked.splitlines()[3])
        self.assertNotIn("debug.getregistry()", MODULE.lua_splitlines(masked)[0])
        self.assertNotIn("debug.getregistry()", MODULE.lua_splitlines(masked)[1])
        self.assertNotIn("DoPeriodicTask", masked.splitlines()[2])

    def test_lua_mask_preserves_escaped_crlf_and_lfcr_short_strings(self):
        source = "local a = 'left" + "\\" + "\r\n" + "debug.getregistry()'\n"
        source += "local b = 'right" + "\\" + "\n\r" + "debug.getregistry()'\n"
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\r\n"), source.count("\r\n"))
        self.assertEqual(masked.count("\n\r"), source.count("\n\r"))
        self.assertNotIn("debug.getregistry()", masked)

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
        self.assertEqual(matches, [])

    def test_lua_cr_only_comments_preserve_code_and_line_numbers(self):
        source = "-- comment with fake debug.getregistry()\rdebug.getregistry()\r"
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\r"), source.count("\r"))
        self.assertNotIn("debug.getregistry()", MODULE.lua_splitlines(masked)[0])
        self.assertIn("debug.getregistry()", MODULE.lua_splitlines(masked)[1])

        registrations = MODULE.extract_registration_candidates(
            "modmain.lua", "-- AddAction('fake_action')\rAddAction('real_action')\r"
        )
        self.assertEqual(
            [(item["kind"], item["target"], item["line"]) for item in registrations],
            [("action_definition", "real_action", 2)],
        )

        with tempfile.TemporaryDirectory() as tmp:
            archive = Path(tmp) / "cr-only.zip"
            with zipfile.ZipFile(archive, "w") as zf:
                zf.writestr("modmain.lua", source)
            report = MODULE.audit(archive)
        matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
        self.assertEqual(len(matches), 1)
        self.assertEqual(matches[0]["line"], 2)

    def test_lua_line_scanning_handles_cr_and_lfcr_boundaries(self):
        for newline in ("\r", "\n\r"):
            source = "-- comment with fake debug.getregistry()" + newline + "debug.getregistry()" + newline
            masked = MODULE.mask_lua_noncode(source)
            self.assertEqual(len(masked), len(source))
            self.assertEqual(masked.count(newline), source.count(newline))
            self.assertNotIn("debug.getregistry()", MODULE.lua_splitlines(masked)[0])
            self.assertIn("debug.getregistry()", MODULE.lua_splitlines(masked)[1])

            registrations = MODULE.extract_registration_candidates(
                "modmain.lua",
                "-- AddAction('fake_action')" + newline + "AddAction('real_action')" + newline,
            )
            self.assertEqual(
                [(item["kind"], item["target"], item["line"]) for item in registrations],
                [("action_definition", "real_action", 2)],
            )

            with tempfile.TemporaryDirectory() as tmp:
                archive = Path(tmp) / "line-endings.zip"
                with zipfile.ZipFile(archive, "w") as zf:
                    zf.writestr("modmain.lua", source)
                report = MODULE.audit(archive)
            matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
            self.assertEqual(len(matches), 1)
            self.assertEqual(matches[0]["line"], 2)

    def test_lua_mask_recovers_after_malformed_short_string_newline(self):
        source = "local broken = 'unterminated\n debug.getregistry()\n"
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\n"), source.count("\n"))
        self.assertNotIn("unterminated", MODULE.lua_splitlines(masked)[0])
        self.assertIn("debug.getregistry()", MODULE.lua_splitlines(masked)[1])

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
        self.assertEqual(len(matches), 1)
        self.assertEqual(matches[0]["line"], 2)

    def test_lua_mask_recovers_after_malformed_short_string_crlf(self):
        source = "local broken = 'unterminated\r\n debug.getregistry()\r\n"
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\r\n"), source.count("\r\n"))
        self.assertIn("debug.getregistry()", MODULE.lua_splitlines(masked)[1])

        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
        self.assertEqual(len(matches), 1)
        self.assertEqual(matches[0]["line"], 2)

    def test_lua_mask_clamps_trailing_escape_at_eof(self):
        source = "local broken = 'trailing escape " + "\\"
        masked = MODULE.mask_lua_noncode(source)
        self.assertEqual(len(masked), len(source))
        self.assertEqual(masked.count("\n"), source.count("\n"))

    def test_lua_long_comments_with_equals_levels_are_masked(self):
        source = (
            "--[==[ documentation: debug.getregistry()\n"
            "AddPrefabPostInit('fake', fn)\n"
            "]==]\n"
            "debug.getregistry()\n"
        )
        masked = MODULE.mask_lua_noncode(source)
        self.assertNotIn("debug.getregistry()", "\n".join(masked.splitlines()[:3]))
        self.assertIn("debug.getregistry()", masked.splitlines()[3])

    def test_legacy_signal_fields_and_additive_finding_metadata(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text("debug.getregistry()\n", encoding="utf-8")
            report = MODULE.audit(root)
            finding = next(item for item in report["signals"] if item["category"] == "dynamic_code_or_debug")
            for key in ("path", "line", "category", "snippet", "rule", "evidence",
                        "confidence", "estimated_severity", "explanation",
                        "suggested_fix", "limitations"):
                self.assertIn(key, finding)
            self.assertEqual(report["schema"], "dst-mod-audit/v1")


    def test_short_strings_do_not_create_registration_candidates(self):
        source = (
            """local documentation = "AddAction('fake_action')"\n"""
            """local another = "AddComponentPostInit('fake_component', fn)"\n"""
            "AddAction('real_action')\n"
        )
        found = MODULE.extract_registration_candidates("modmain.lua", source)
        self.assertEqual(
            [(item["kind"], item["target"]) for item in found],
            [("action_definition", "real_action")],
        )


    def test_upvalue_debug_patterns_ignore_comments_and_strings(self):
        source = (
            "-- debug.getupvalue(fn, 1)\n"
            "local short = 'debug.setupvalue(fn, 1, value)'\n"
            "local long = [=[debug.getinfo(fn)]=]\n"
            "debug.getupvalue(fn, 1)\n"
            "debug.setupvalue(fn, 1, value)\n"
            "debug.getinfo(fn)\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "dynamic_code_or_debug"]
        self.assertEqual([item["line"] for item in matches], [4, 5, 6])
        self.assertTrue(all(item["confidence"] == "low" for item in matches))
        self.assertTrue(all(item["evidence_type"] == "textual_indicator" for item in matches))

    def test_task_and_listener_lifecycle_are_api_indicators_not_cleanup_proof(self):
        source = (
            "local task = inst:DoPeriodicTask(1, OnTick)\n"
            "task:Cancel()\n"
            "inst:ListenForEvent('death', OnDeath)\n"
            "inst:RemoveEventCallback('death', OnDeath)\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        tasks = [item for item in report["signals"] if item["category"] == "task_lifecycle"]
        listeners = [item for item in report["signals"] if item["category"] == "listener_lifecycle"]
        self.assertEqual(len(tasks), 2)
        self.assertEqual(len(listeners), 2)
        self.assertTrue(all(item["confidence"] == "low" for item in tasks + listeners))
        self.assertIn("Task handles are not correlated", tasks[0]["limitations"][-1])
        self.assertIn("not matched to removals", listeners[0]["limitations"][-1])

    def test_periodic_task_without_cancel_is_not_labeled_as_confirmed_leak(self):
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text("inst:DoPeriodicTask(1, OnTick)\n", encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "task_lifecycle"]
        self.assertEqual(len(matches), 1)
        self.assertEqual(matches[0]["estimated_severity"], "context_dependent")
        self.assertIn("missing Cancel is not inferred", matches[0]["limitations"][-1])

    def test_pathfinding_names_are_low_confidence_lexical_indicators(self):
        source = (
            "-- open_list is mentioned in documentation\n"
            "local docs = 'closed_list'\n"
            "local open_list = {}\n"
            "local closed_list = {}\n"
            "FindPath(start, goal)\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "pathfinding_structure"]
        self.assertEqual([item["line"] for item in matches], [3, 4, 5])
        self.assertTrue(all(item["confidence"] == "low" for item in matches))
        self.assertTrue(all("no route or A* correctness analysis" in item["limitations"][-1] for item in matches))

    def test_stategraph_and_master_authority_signals_ignore_documentation(self):
        source = (
            "-- TheWorld.ismastersim and SetPristine are documentation\n"
            "local docs = 'AddStategraphPostInit'\n"
            "AddStategraphPostInit('wilson', fn)\n"
            "if TheWorld.ismastersim then\n"
            "    inst:SetPristine()\n"
            "end\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        matches = [item for item in report["signals"] if item["category"] == "stategraph_and_authority"]
        self.assertEqual([item["line"] for item in matches], [3, 4, 5])
        self.assertTrue(all(item["confidence"] == "low" for item in matches))

    def test_duplicate_listener_candidate_ignores_comments_and_strings(self):
        source = (
            "-- inst:ListenForEvent('death', OnDeath)\n"
            "local docs = 'inst:ListenForEvent(\"death\", OnDeath)'\n"
            "inst:ListenForEvent('death', OnDeath)\n"
            "inst:ListenForEvent('death', OnDeath)\n"
            "inst:ListenForEvent('death', OtherHandler)\n"
        )
        findings = MODULE.find_duplicate_listener_registration_candidates("modmain.lua", source)
        self.assertEqual(len(findings), 1)
        self.assertEqual(findings[0]["event"], "death")
        self.assertEqual(findings[0]["callback"], "OnDeath")
        self.assertEqual(findings[0]["lines"], [3, 4])
        self.assertEqual(findings[0]["confidence"], "low")
        self.assertIn("not proof of duplicate live listeners", findings[0]["limitations"][1])

    def test_audit_adds_duplicate_listener_field_without_breaking_schema(self):
        source = (
            "inst:ListenForEvent('death', OnDeath)\n"
            "inst:ListenForEvent('death', OnDeath)\n"
        )
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "modmain.lua").write_text(source, encoding="utf-8")
            report = MODULE.audit(root)
        self.assertEqual(report["schema"], "dst-mod-audit/v1")
        self.assertEqual(len(report["potential_duplicate_listener_registrations"]), 1)

if __name__ == "__main__":
    unittest.main()
