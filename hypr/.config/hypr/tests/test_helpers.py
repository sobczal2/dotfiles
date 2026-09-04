import json
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class Helpers(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.bin = self.root / 'bin'
        self.bin.mkdir()
        self.log = self.root / 'calls'
        self.env = dict(os.environ, PATH=str(self.bin) + ':' + os.environ['PATH'],
                        CALLS=str(self.log), PICTURES=str(self.root / 'Pictures'), MUTED='false',
                        ACTIVE_WINDOW='{}', CAPTURE_ARGS=str(self.root / 'geometry'))
        for name, body in {
            'pamixer': 'case "$*" in *--get-mute*) echo "$MUTED";; *--get-volume*) echo 0;; *) printf "%s\\n" "$*" >> "$CALLS";; esac',
            'notify-send': 'printf "%s\\n" "$*" >> "$CALLS"',
            'slurp': '[ -n "${SELECTION:-}" ] || exit 1; echo "$SELECTION"',
            'xdg-user-dir': '[ "$1" = PICTURES ] || exit 1; echo "$PICTURES"',
            'grim': 'if [ "${FAIL_CAPTURE:-0}" = 1 ]; then exit 1; fi; printf "%s\\n" "$@" > "$CAPTURE_ARGS"; printf PNG > "${@: -1}"',
            'wl-copy': 'cat >/dev/null',
            'hyprctl': 'printf "%s\\n" "$ACTIVE_WINDOW"',
        }.items():
            p = self.bin / name
            p.write_text('#!/bin/bash\n' + body + '\n')
            p.chmod(0o755)

    def run_script(self, name, arg):
        return subprocess.run(['bash', str(ROOT / 'scripts' / name), arg], env=self.env,
                              capture_output=True, text=True)

    def test_zero_volume_is_numeric(self):
        self.assertEqual(self.run_script('volume_control.sh', '--dec').returncode, 0)
        self.assertIn('int:value:0', self.log.read_text())

    def test_microphone_uses_source_toggle(self):
        self.assertEqual(self.run_script('volume_control.sh', '--toggle-mic').returncode, 0)
        self.assertIn('--default-source -t', self.log.read_text())

    def test_muted_microphone_decrease_unmutes(self):
        self.env['MUTED'] = 'true'
        self.assertEqual(self.run_script('volume_control.sh', '--mic-dec').returncode, 0)
        self.assertIn('--default-source -u', self.log.read_text())

    def test_cancel_does_not_capture_or_notify(self):
        self.assertEqual(self.run_script('screenshot.sh', '--area').returncode, 0)
        self.assertFalse(self.log.exists())
        self.assertFalse((self.root / 'Pictures').exists())

    def test_failed_capture_has_no_notification_or_empty_file(self):
        self.env['FAIL_CAPTURE'] = '1'
        self.assertNotEqual(self.run_script('screenshot.sh', '--now').returncode, 0)
        self.assertFalse(self.log.exists())
        self.assertEqual(list((self.root / 'Pictures/Screenshots').iterdir()), [])

    def test_capture_creates_picture_directory(self):
        self.assertEqual(self.run_script('screenshot.sh', '--now').returncode, 0)
        self.assertEqual(len(list((self.root / 'Pictures/Screenshots').glob('*.png'))), 1)
        self.assertIn('Screenshot taken', self.log.read_text())

    def test_no_active_window_does_not_notify(self):
        self.assertNotEqual(self.run_script('screenshot.sh', '--active').returncode, 0)
        self.assertFalse(self.log.exists())

    def test_active_window_geometry(self):
        self.env['ACTIVE_WINDOW'] = json.dumps({'mapped': True, 'at': [-100, 40], 'size': [800, 600]})
        self.assertEqual(self.run_script('screenshot.sh', '--active').returncode, 0)
        self.assertEqual((self.root / 'geometry').read_text().splitlines()[:2], ['-g', '-100,40 800x600'])

    def test_area_geometry(self):
        self.env['SELECTION'] = '10,20 300x400'
        self.assertEqual(self.run_script('screenshot.sh', '--area').returncode, 0)
        self.assertEqual((self.root / 'geometry').read_text().splitlines()[:2], ['-g', '10,20 300x400'])


if __name__ == '__main__':
    unittest.main()
