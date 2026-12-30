import subprocess
import sys
import unittest
from pathlib import Path

from qt_test_case import QtTestCase

from zapzap.whats_decybersec import (
    FIRST_RUN_DEFAULTS,
    FIRST_RUN_KEY,
    apply_first_run_defaults,
)
from zapzap.core.config.settings_manager import SettingsManager

ROOT = Path(__file__).resolve().parents[1]


class WhatsDecybersecTests(QtTestCase):
    def setUp(self):
        for key in (FIRST_RUN_KEY, *FIRST_RUN_DEFAULTS):
            SettingsManager.remove(key)
            self.addCleanup(SettingsManager.remove, key)

    def test_first_run_shows_only_whatsapp(self):
        apply_first_run_defaults()
        self.assertFalse(SettingsManager.get("system/sidebar", True))
        self.assertFalse(SettingsManager.get("system/menubar", True))

    def test_later_runs_keep_the_users_choice(self):
        apply_first_run_defaults()
        SettingsManager.set("system/sidebar", True)
        apply_first_run_defaults()
        self.assertTrue(SettingsManager.get("system/sidebar", False))

    def test_visible_texts_use_the_new_name_and_keep_translations(self):
        code = (
            "import zapzap.__main__\n"
            "from zapzap.core.i18n.translation_manager import TranslationManager\n"
            "TranslationManager.apply()\n"
            "from gettext import gettext as _\n"
            "print(_('ZapZap Settings'))\n"
        )
        result = subprocess.run(
            [sys.executable, "-c", code], cwd=ROOT, text=True,
            capture_output=True, check=True,
            env={**__import__("os").environ, "LANGUAGE": "es"},
        )
        self.assertIn("Whats-Decybersec", result.stdout)
        self.assertIn("Configura", result.stdout)

    def test_no_donation_requests_remain(self):
        for path in (ROOT / "zapzap").rglob("*.py"):
            text = path.read_text(encoding="utf-8").casefold()
            for word in ("paypal", "ko-fi", "support zapzap", "sponsor"):
                self.assertNotIn(word, text, path)


if __name__ == "__main__":
    unittest.main()
