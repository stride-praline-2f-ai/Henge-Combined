"""Exercise the release gate with a real, previously verified ad-hoc signed fixture."""
import sys
import tempfile
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / 'ci'))
from verify_archive import verify


def check_mutations(ipa, source, engine):
    verify(ipa, source, engine)
    with tempfile.TemporaryDirectory() as tmp:
        altered = Path(tmp) / 'tampered.ipa'
        for target, message in [('Payload/Henge.app/henge-jit.js', 'henge-jit.js'),
                                ('Payload/Henge.app/Henge', 'Expected thin arm64 executable'),
                                ('Payload/Henge.app/Info.plist', 'build stamp')]:
            with zipfile.ZipFile(ipa) as original, zipfile.ZipFile(altered, 'w') as out:
                for entry in original.infolist():
                    data = original.read(entry)
                    if entry.filename == target:
                        if target.endswith('plist'):
                            import plistlib
                            info = plistlib.loads(data)
                            info['HengeBuildCommit'] = '000000000000'
                            data = plistlib.dumps(info)
                        else:
                            data = bytes([data[0] ^ 1]) + data[1:]
                    out.writestr(entry, data)
            try:
                verify(altered, source, engine)
            except ValueError as exc:
                if str(exc) != message:
                    raise
            else:
                raise AssertionError(target)
    print('Rejected altered JavaScript, architecture and engine stamp')


if __name__ == '__main__':
    check_mutations(*(Path(arg) for arg in sys.argv[1:]))
