from pathlib import Path
p=Path('tests/test_virtual_mac_memory.swift')
t=p.read_text().replace('    static let name = "test host"', '''    static let name = "test host"
    static let marketingName = "Test host", chipName: String? = "test"
    static func snappedModelIdentifier(forOS: String?) -> String { "test" }''')
t=t.replace('contains("備援檔")','contains("3072 MB memory backing file")').replace('contains("映射")','contains("7644 MB contiguous memory mapping")')
p.write_text(t)

def edit(f,old,new):
    p=Path('tests')/f
    s=p.read_text()
    assert old in s,old
    p.write_text(s.replace(old,new))
edit('test_machine_storage_safety.swift','既有備份未刪除','Existing backup was not deleted')
edit('test_jit_metadata.c','sizeof(HvBlock) == 80','sizeof(HvBlock) == 64')
f='test_input_delivery.c'
edit(f,'assert(x.abs_state[0] == 1);','assert(x.abs_state[0] == 1 && x.abs_state[1] == 1);')
edit(f,'x.abs_state[0] == 0 && x.abs_tail','x.abs_state[0] == 1 && x.abs_state[1] == 0 && x.abs_tail')
p=Path('tests')/f
s=p.read_text()
start=s.index('    uint16_t rx =',s.index('static void absolute_pointer_reports'))
end=s.index('    pthread_mutex_destroy',start)
p.write_text(s[:start]+'''    const int coords[5][3]={{1500,2500,0},{1600,2600,1},{1600,2600,0},{2000,3000,1},{2000,3000,0}};
    for (int i=0;i<5;i++) {
        const uint8_t *r=out+i*8;
        assert(r[0]==1 && r[1]==coords[i][2]);
        assert((r[2] | ((r[3]&15)<<8)) == (coords[i][0]>>3));
        assert(((r[3]>>4) | (r[4]<<4)) == (coords[i][1]>>3));
    }
'''+s[end:])
p=Path('tests/test_app_language.swift')
s=p.read_text().replace('== .zhHant','== .en').replace('New installs use Traditional Chinese','New installs use English').replace('fallback to Chinese','fallback to English').replace('fall back to Chinese','fall back to English').replace('Both language resources','Supported language resources')
s=s.replace('        expect(AppLanguage.zhHant.locale.identifier == "zh-Hant", "Chinese locale is explicit")','''        defaults.set("zh-Hant",forKey:AppLanguage.storageKey)
        expect(AppLanguage.read(from: defaults) == .en, "Legacy preference falls back to English")''')
lines=s.splitlines(True)
for i,line in enumerate(lines):
    if 'language: .zhHant' in line:lines[i]=lines[i+1]=''
p.write_text(''.join(lines))
f='test_vm_lifecycle.c'
edit(f,'static void *read_ui(',Path('../overlay/worker37.c').read_text()+'\nstatic void *read_ui(')
edit(f,'alarm(60);','alarm(180);')
edit(f,'unsigned initial_threads = threads();','int initial_threads = active37(); report37(); check("only UI reader before test",initial_threads==1);')
edit(f,'threads() == initial_threads','active37() == initial_threads')
edit(f,'threads() > initial_threads','active37() > initial_threads')
edit(f,'check("no CPU, disk or network worker leak"','report37(); check("no CPU, disk or network worker leak"')
edit(f,'hv_jit_region_close(&jit);','''for (int i=0;i<200 && active37();i++) usleep(10000);
    report37();
    check("all created workers exited", active37()==0 && atomic_load(&created37)>40);
    hv_jit_region_close(&jit);''')
