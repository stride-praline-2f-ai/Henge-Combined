from pathlib import Path
p=Path('tests/test_virtual_mac_memory.swift')
t=p.read_text().replace('    static let name = "test host"', '''    static let name = "test host"
    static let marketingName = "Test host", chipName: String? = "test"
    static func snappedModelIdentifier(forOS: String?) -> String { "test" }''')
t=t.replace('contains("備援檔")','contains("3072 MB memory backing file")').replace('contains("映射")','contains("7644 MB contiguous memory mapping")')
p.write_text(t)
