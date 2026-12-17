"""Synthetic archive. No Apple payloads, downloads or device credentials."""
from pathlib import Path
import plistlib, subprocess, tempfile, zipfile
item = {'Manifest': {'OS': {'Info': {'Path':'OS.dmg'}}}}
xml = plistlib.dumps({'ProductVersion':'27.2', 'ProductBuildVersion':'26B123',
                       'SupportedProductTypes':['VirtualMac2,1'], 'BuildIdentities':[item]*1024})
with tempfile.TemporaryDirectory() as tmp:
    files=[Path(tmp).resolve()/name for name in ('26B123.ipsw','extra.ipsw')]
    for extra,file in enumerate(files):
        with zipfile.ZipFile(file,'w',compression=zipfile.ZIP_DEFLATED) as z:
            with z.open('BuildManifest.plist','w') as member:
                at = xml.index(b'</plist>')
                member.write(xml[:at])
                remaining=(128<<20)+extra-len(xml)
                while remaining:
                    n=min(1<<20,remaining)
                    member.write(b' '*n)
                    remaining-=n
                member.write(xml[at:])
            z.writestr('OS.dmg',b'test only')
    subprocess.run(['/usr/bin/time','-l','build/manifest-boundary',*files],check=True,timeout=90)
