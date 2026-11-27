"""Run with PWSH pointing to PowerShell 7 (or powershell.exe on Windows)."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'scripts' / 'Import-Pack.ps1'


class ImportPackTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / 'scripts').mkdir()
        shutil.copy2(SCRIPT, self.root / 'scripts')
        self.target = self.root / 'packs/RugrebBiomes'
        self.source = self.root / '.local/import/RugrebBiomes'
        for directory in (self.target, self.source):
            (directory / 'Server').mkdir(parents=True)
            (directory / 'manifest.json').write_text(json.dumps({'Group': 'Rugreb', 'Name': 'RugrebBiomes'}))
        (self.target / 'Server/old.json').write_text('{}')
        (self.target / 'Server/changed.json').write_text('{"old":true}')
        (self.source / 'Server/changed.json').write_text('{"new":true}')
        (self.source / 'Server/instance.bson').write_bytes(bytes(range(256)))

    def run_import(self, *args, success=True):
        result = subprocess.run([os.environ.get('PWSH', 'pwsh'), '-NoProfile', '-NonInteractive', '-File',
                                 str(self.root / 'scripts/Import-Pack.ps1'), *args], capture_output=True, text=True)
        self.assertEqual(result.returncode == 0, success, result.stdout + result.stderr)
        return result

    def test_import_backup_repeat_and_binary(self):
        manifest = (self.target / 'manifest.json').read_bytes()
        self.run_import()
        self.assertEqual((self.target / 'Server/instance.bson').read_bytes(), bytes(range(256)))
        self.assertEqual((self.target / 'Server/changed.json').read_text(), '{"new":true}')
        self.assertTrue((self.target / 'Server/old.json').exists())
        self.assertEqual((self.target / 'manifest.json').read_bytes(), manifest)
        backups = list((self.root / '.local/backups').glob('import-*'))
        self.assertEqual(len(backups), 1)
        self.assertEqual((backups[0] / 'RugrebBiomes/Server/changed.json').read_text(), '{"old":true}')
        self.run_import()
        self.assertEqual(len(list((self.root / '.local/backups').glob('import-*'))), 1)

    def test_whatif_no_writes(self):
        self.run_import('-WhatIf')
        self.assertFalse((self.root / '.local/backups').exists())
        self.assertEqual((self.target / 'Server/changed.json').read_text(), '{"old":true}')

    def test_invalid_json_no_partial_import(self):
        (self.source / 'Server/broken.json').write_text('{')
        result = self.run_import(success=False)
        self.assertIn('ConvertFrom-Json', result.stderr)
        self.assertFalse((self.root / '.local/backups').exists())
        self.assertEqual((self.target / 'Server/changed.json').read_text(), '{"old":true}')

    def test_wrong_pack(self):
        (self.source / 'manifest.json').write_text('{"Name":"Other","Group":"Other"}')
        result = self.run_import(success=False)
        self.assertIn('Wrong pack identity', result.stderr)
        self.assertFalse((self.root / '.local/backups').exists())

    def test_overlap(self):
        result = self.run_import('-SourceDirectory', str(self.target), success=False)
        self.assertIn('non-overlapping', result.stderr)

    def test_explicit_source_with_spaces(self):
        other = self.root / 'export with spaces'
        shutil.move(self.source, other)
        self.run_import('-SourceDirectory', str(other))
        self.assertTrue((self.target / 'Server/instance.bson').exists())

    @unittest.skipIf(os.name == 'nt', 'Symlink creation requires Windows privileges')
    def test_symlink_rejected(self):
        (self.source / 'Server/link').symlink_to(self.target, target_is_directory=True)
        result = self.run_import(success=False)
        self.assertIn('Links/junctions', result.stderr)
        self.assertFalse((self.root / '.local/backups').exists())

    def test_file_directory_conflict_before_writes(self):
        (self.target / 'Server/instance.bson').mkdir()
        result = self.run_import(success=False)
        self.assertIn('directory where a file', result.stderr)
        self.assertFalse((self.root / '.local/backups').exists())


if __name__ == '__main__':
    unittest.main()
