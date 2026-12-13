"""Checks for the Windows workstation setup allowlist and script."""

from __future__ import annotations

import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import unittest


SETUP = Path(__file__).resolve().parents[1] / "setup"


class SetupManifestTests(unittest.TestCase):
    def setUp(self):
        self.manifest = json.loads((SETUP / "toolchain.json").read_text(encoding="utf-8"))
        self.script = (SETUP / "windows.ps1").read_text(encoding="utf-8")

    def test_allowlist_is_free_pinned_and_https(self):
        self.assertEqual(self.manifest["budget_eur"], 0)
        for entry in self.manifest["winget"]:
            self.assertRegex(entry["id"], r"\A[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+\Z")
            self.assertTrue("command" in entry or "paths" in entry, entry["id"])
        for entry in self.manifest["vendor_installers"]:
            self.assertTrue(entry["url"].startswith("https://"), entry["name"])
        for repository in self.manifest["vpm"]["repositories"]:
            self.assertTrue(repository["url"].startswith("https://"), repository["for"])
        for package in self.manifest["unity_packages"]:
            self.assertRegex(package["url"], r"\Ahttps://github\.com/.+#v\d+\.\d+\.\d+\Z")
        unity = self.manifest["unity"]
        self.assertRegex(unity["changeset"], r"\A[0-9a-f]{12}\Z")
        self.assertIn(unity["version"], unity["editor"])
        server = self.manifest["mcp"]["unity"]
        self.assertIn("mcpforunityserver==10.3.0", server["args"])
        self.assertEqual(server["env"], {"DISABLE_TELEMETRY": "1"})

    def test_script_keeps_secrets_licenses_and_bypasses_out(self):
        self.assertNotRegex(self.script, r"\$env:[A-Z_]*(KEY|TOKEN|SECRET|PASSWORD)\w*\s*=")
        self.assertNotIn("danger-full-access", self.script)
        self.assertNotIn("--dangerously", self.script)
        accept = [line for line in self.script.splitlines() if "--accept-package-agreements" in line or "--childModules" in line]
        self.assertTrue(accept)
        self.assertTrue(all("$AcceptAgreements" in line for line in accept), accept)

    @unittest.skipUnless(os.name == "nt", "runs the PowerShell plan on Windows")
    def test_plan_mode_reports_without_changes(self):
        shells = [shell for shell in ("powershell", "pwsh") if shutil.which(shell)]
        self.assertTrue(shells)
        for shell in shells:
            with self.subTest(shell=shell):
                result = subprocess.run(
                    [shell, "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(SETUP / "windows.ps1"), "-Json"],
                    capture_output=True, text=True, timeout=300, check=False)
                self.assertEqual(result.returncode, 0, result.stderr)
                report = json.loads(result.stdout)
                self.assertEqual(report["mode"], "plan")
                statuses = {item["status"] for item in report["results"]}
                self.assertLessEqual(statuses, {"present", "missing", "needs-agreement"}, report["results"])
                self.assertTrue(any(re.search("Sign in", line) for line in report["still_for_the_user"]))


if __name__ == "__main__":
    unittest.main()
