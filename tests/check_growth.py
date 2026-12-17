"""Exercise production GPT expansion on disposable files with no guest OS."""
from pathlib import Path
import struct, subprocess, tempfile, zlib

storage = Path('ios/Henge/ExternalInstallStorage.swift').read_text()
a = storage.index('    nonisolated static func volumeFreeBytes(')
free = storage[a:storage.index('\n    }',a)+6]
s = Path('ios/Henge/Machines.swift').read_text()
start = s.index('    nonisolated private static func performDiskExpansion(')
end = s.index('    @discardableResult',start)
Path('build/growth.swift').write_text('''import Foundation
import Darwin
import zlib

enum ExternalInstallStorage {
''' + free + '''
}
enum ByteText { static func string(_ n: UInt64) -> String { String(n) } }
@main enum Check {
    static func main() async {
        let file = URL(fileURLWithPath: CommandLine.arguments[1])
        do {
            try await performDiskExpansion(diskURL: file, newBytes: Int64(CommandLine.arguments[2])!,
                                           approvedRoot: file.deletingLastPathComponent(), validating: nil)
        } catch { print(error.localizedDescription); exit(2) }
    }
''' + s[start:end] + '\n}\n')
sources = ['MachineStorageSafety']
subprocess.run(['swiftc','-swift-version','5','-parse-as-library',*['ios/Henge/'+name+'.swift' for name in sources],
                'build/growth.swift','-o','build/growth'],check=True,timeout=90)
sector = 512
def pack(fmt,*args):
    return struct.pack('<'+fmt,*args)
def make(kind):
    disk = bytearray(256*sector)
    disk[450] = 0xee
    disk[510:512] = b'\x55\xaa'
    table = bytearray(512)
    table[0] = 1
    table[32:48] = pack('QQ',16,127)
    table[128:144] = bytes.fromhex('727663520079aa11aa1100306543ecac')
    table[160:176] = pack('QQ',120 if kind=='overlap' else 192,223)
    for i in (1,255):
        header = bytearray(512)
        header[:56] = pack('8sIIIIQQQQ',b'EFI PART',65536,92,0,0,i,256-i,3,253)
        header[72:92] = pack('QIII',2 if i==1 else 254,4,128,zlib.crc32(table))
        header[16:20] = pack('I',zlib.crc32(header[:92]))
        disk[i*sector:(i+1)*sector] = header
        j = 2 if i==1 else 254
        disk[j*sector:(j+1)*sector] = table
    disk[192*sector:224*sector] = b'R'*(32*sector)
    if kind=='header': disk[sector+16] ^= 1
    if kind=='table': disk[2*sector+10] ^= 1
    return disk

with tempfile.TemporaryDirectory() as tmp:
    path = Path(tmp).resolve()/'disk.img'
    for kind in ('header','table','overlap','shrink','unaligned','valid'):
        original = make(kind)
        path.write_bytes(original)
        new = {'shrink':128*sector,'unaligned':512*sector+1}.get(kind,512*sector)
        result = subprocess.run(['build/growth',str(path),str(new)],timeout=10)
        disk = path.read_bytes()
        if kind != 'valid':
            assert result.returncode == 2 and disk == original,kind
            continue
        assert result.returncode == 0 and len(disk)==new
        table = disk[1024:1536]
        assert disk[-1024:-512] == table
        for i in (1,511):
            header = bytearray(disk[i*512:i*512+92])
            assert header[24:40] == pack('QQ',i,512-i)
            assert header[88:92] == pack('I',zlib.crc32(table))
            expected = header[16:20]
            header[16:20] = bytes(4)
            assert expected==pack('I',zlib.crc32(header))
        lo,hi = struct.unpack('<QQ',table[160:176])
        assert lo > 255 and hi < 510 and hi-lo==31
        assert disk[lo*512:(hi+1)*512] == original[192*512:224*512] == disk[192*512:224*512]
print('GPT growth: five unchanged rejections, dual CRCs and recovery copy passed')
