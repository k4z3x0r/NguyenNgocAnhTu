import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

import sync_upstream_rules as sync
import audit_routes as audit


class RulesTest(unittest.TestCase):
    def test_live_lists(self):
        sync.check_synced()

    def test_boundaries(self):
        guard = {"pay.bank.vn"}
        for domain in ("bank.vn", "pay.bank.vn", "m.pay.bank.vn"):
            self.assertTrue(sync.overlaps(domain, guard))
        self.assertFalse(sync.overlaps("repay.bank.vn", guard))

    def test_route_boundaries(self):
        suffix = ("DOMAIN-SUFFIX", "example.org")
        self.assertTrue(audit.matches("Upload.Example.Org.", suffix))
        self.assertFalse(audit.matches("notexample.org", suffix))
        self.assertFalse(audit.matches("example.org.test", suffix))
        self.assertFalse(audit.matches("a.example.org", ("DOMAIN", "example.org")))
        self.assertTrue(audit.matches("upload.example.org", ("DOMAIN-KEYWORD", "upload")))

    def test_blocked_upload_is_detected(self):
        blocked = {"Ads": [("DOMAIN-SUFFIX", "googleapis.com")]}
        result = audit.conflicts(audit.UPLOAD, blocked)
        self.assertIn("firebasestorage.googleapis.com", [item[0] for item in result])
        self.assertNotIn("cdn.locketcamera.com", [item[0] for item in result])

    def test_repeat_sync(self):
        with tempfile.TemporaryDirectory() as temp, patch.object(sync, "RULES_DIR", Path(temp)):
            folder = Path(temp)
            ads = folder / "Ads.list"
            ads.write_text("", encoding="utf-8")
            (folder / "sync-exceptions.txt").write_text("Safe.vn # protected", encoding="utf-8")
            for name in ("Banking_VN", "Direct", "Gaming_Direct"):
                (folder / (name + ".list")).write_text("DOMAIN,bank.vn", encoding="utf-8")
            with patch.object(sync, "update_counts"), patch.object(sync, "fetch_domains",
                    return_value={"ad.vn", "a.safe.vn", "bank.vn", "cdn.bank.vn"}):
                sync.sync_rules(dry_run=True)
                self.assertEqual(ads.read_bytes(), b"")
                sync.sync_rules()
                before = ads.read_bytes()
                sync.sync_rules()
                self.assertEqual(before, ads.read_bytes())
                self.assertEqual(ads.read_text().splitlines()[-1], "DOMAIN-SUFFIX,ad.vn")
                self.assertEqual(ads.read_text().count("DOMAIN-SUFFIX"), 1)
                (folder / "sync-exceptions.txt").write_text("ad.vn", encoding="utf-8")
                with self.assertRaises(ValueError):
                    sync.check_synced()
                (folder / "Direct.list").unlink()
                with self.assertRaises(ValueError):
                    sync.read_protected()


if __name__ == "__main__":
    unittest.main()
