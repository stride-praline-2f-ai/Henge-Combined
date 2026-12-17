"""Exercise failure precedence, feature inference, timing, privacy and VM boundaries."""
import io
import sys
import json
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "thermal"))
from device_report import analyze, sessions

lines = []
def add(t, event, **fields):
    lines.append(json.dumps(dict(schema=1, event=event, ms=t, fields=fields, build=270,
                                 run="5e92b951-c046-4428-980e-66968ed74c05")))

add(0,"preparing")
add(1,"boot",intel=1,restored=1)
add(2,"running")
add(3,"policy",parkAllowed=1)
add(4,"displayRequest",width=1280,height=720)
add(5,"display",width=1920,height=1080)
add(6,"display",width=1280,height=720)
add(9,"sample",touchStatus=4,balloonTarget=64,balloonActual=0,parks=0)
add(10,"touch",touchStatus=2)
add(1010,"context",elapsedMs=800,guestExec=3)
add(1030,"renderFault",elapsedMs=1000,causeMask=10,missingAttachments=3)
add(1080,"context",elapsedMs=1080,guestExec=5)
add(2000,"graphics",windows=10,guestExec=8,presentCompleted=1,missingAttachments=3)
add(3000,"preparing")
add(3001,"boot",intel=1)
add(3005,"sample",parks=10,ackWaits=89,planReplays=5,balloonActual=64,tsoTranslations=10)
add(3006,"pressureRequest",balloonStalled=1)
add(3007,"graphics",gpuErrors=1,presentCompleted=3,windows=1)
add(3008,"actionFailure",result=2,CANARY=99)
a,b = [analyze(r) for r in sessions(io.StringIO("\n".join(lines)))]
f,g = a["features"],b["features"]
assert f["timer"] == f["Intel"] == f["memory return"] == "untested"
assert f["touch helper"] == ["Accessibility denied","connected"]
assert f["restore"] == "VM resumed" and g["restore"] == "untested"
assert f["resize"][0]["delayMs"]==2 and g["resize"]=="untested"
assert a["graphics"]["guestExec"]==8 and a["graphics"]["missingAttachments"]==3
assert len(a["incidents"][0]["signals"])==2
assert [p["offsetMs"] for p in a["incidents"][0]["context"]]==[-200,0,80]
assert g["memory return"]=="guest response stalled" and g["graphics"]=="failure recorded"
assert g["Intel"]=="mode-specific translation published" and g["timer"]=="park recorded"
assert not b["incidents"] and len(b["failures"])==1 and "CANARY" not in json.dumps(b)
try:
    list(sessions(['{"event":"partial"']))
    raise AssertionError("accepted torn line")
except ValueError:
    pass
print("Device analysis passed across two VM starts, partial records, privacy, issue context and feature outcomes")

if len(sys.argv) == 2:
    import re
    from device_report import RENDER
    root = Path(sys.argv[1])
    metal = (root / "devices/pvg_metal.m").read_text()
    swift = (root / "ios/Henge/DeviceReport.swift").read_text()
    keys = re.findall(r'\.(\w+)',swift.split('static let keys: [F] = [',1)[1].split(']',1)[0])
    names = re.findall(r'\bR\w+',metal.split('enum ReportCounter {',1)[1].split('RCount',1)[0])
    order = """RExec RComplete RFailure RLastError RMap RUpload RAlpha RClear RPending RReadbackRace
        RBlitFail RMissing RCompute RNoSurface RNoDrawable RReplaced RPresent RWaitMax RGap RGapMax
        RException RWarning RScanout RDeferred RPresented RPresentError RPrepareFail RFirstWarning
        RLastWarning REncodeMax RCommitMax RPresentMax RComputeBuild RComputeHit RArchiveLoaded
        RArchiveStored RArchiveFallback RShaderMax RRetryLimit""".split()
    assert names == order and keys == RENDER and len(names) == len(keys) == 39
    assert 'complain:' not in metal and metal.count('complainAt:__LINE__') >= 50
    print('All 39 graphics fields match in Metal, Swift and offline analysis')

lines.clear()
add(10,"policy",parkAllowed=1,cap=30)
for i in range(91):
    add(100+i*10000,"sample",elapsedMs=10000,cpuMs=5000,frames=300,parks=5*i,
        state=1,blocks=100000*i,chargingState=1,batteryPercent=95-i//45)
add(901000,"background")
add(902000,"backgroundSave",result=-1)
add(950100,"sample",elapsedMs=50000,cpuMs=1000,chargingState=1,batteryPercent=75,state=1)
add(960100,"sample",elapsedMs=10000,cpuMs=5000,chargingState=2,batteryPercent=80,state=1)
add(970100,"sample",elapsedMs=10000,cpuMs=6000,chargingState=2,batteryPercent=81,state=1)
add(980100,"sample",elapsedMs=10000,cpuMs=2500,chargingState=1,batteryPercent=80,state=1)
report = analyze(next(sessions(io.StringIO("\n".join(lines)))))
w = report["performance"]
assert len(w["intervals"]) == 91 and len(w["unplugged"]) == 1
assert w["unplugged"][0]["pointsPerHour"] == 8 and w["intervals"][0]["hostCpuCores"] == 0.5
assert w["intervals"][0]["blocksPerSec"] == 10000 and w["intervals"][0]["framesPerSec"] == 30
assert report["alerts"] == {"backgroundSave":1}
print("Unplugged, charging, resume, missing interval and cumulative rates passed")
