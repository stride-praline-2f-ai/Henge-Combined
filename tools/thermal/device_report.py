#!/usr/bin/env python3
"""Read Henge's allowlisted JSONL offline. Output only numeric data and fixed labels."""
import json
import sys
from collections import Counter
from uuid import UUID

CAUSES = {
    1: "GPU completion or exception", 2: "attachment, compute or pipeline",
    4: "missing surface or failed copy", 8: "drawable acquisition",
    16: "swaps without a present", 32: "empty alpha during updates",
    64: "long submission gap", 128: "late session tick", 256: "renderer warning",
    512: "slow encoding or commit", 1024: "late present completion", 2048: "drawable retry exhausted",
}
TOUCH = ["off", "waiting for helper", "connected", "guest too old", "Accessibility denied",
         "guest touchscreen setup failed", "guest helper timed out"]
RENDER = ("guestExec gpuCompleted gpuErrors lastGpuError mappings uploads alphaPresent alphaEmpty "
          "alphaPending staleReadbacks copyFailures missingAttachments computeSkipped missingSurface "
          "missingDrawable replacedLayer presents drawableWaitMaxMs gapsOver100ms maxSubmitGapMs "
          "exceptions renderWarnings swaps throttled presentCompleted presentErrors pipelineFailure "
          "firstWarningLine lastWarningLine encodeMaxMs commitMaxMs presentCompletionMaxMs computeBuilt "
          "computeReused archiveLoaded archiveStored archiveFallback shaderSetupMaxMs drawableRetryLimit").split()
PEAK = {k for k in RENDER if k.endswith("MaxMs")} | {"maxSubmitGapMs"}
COUNTERS = "parks wfiWaits ackWaits translations planReplays tsoTranslations apfTranslations evictions flushes tx rx dnsTimeout blocks".split()
HOST = "width height activeCpu thermal cap pressureLevel lpm reserve availableMiB residentJitMiB metalMiB batteryPercent chargingState brightnessPercent remote externalDisplay cpuMs elapsedMs frames irqWake idleWake remoteRate remoteInputs remoteAudioSkipped remoteHidden".split()


def sessions(stream):
    run = None
    rows = []
    for number, line in enumerate(stream, 1):
        if not line.strip():
            continue
        try:
            r = json.loads(line)
            f = r["fields"]
            identity = (UUID(r["run"]), r["build"])
            if (r["schema"] != 1 or type(r["ms"]) is not int or type(r["build"]) is not int
                    or not isinstance(r["event"], str) or not isinstance(f, dict)
                    or not all(type(v) is int for v in f.values())):
                raise ValueError()
        except (KeyError, TypeError, ValueError, AttributeError):
            raise ValueError(f"Invalid report row {number}") from None
        if rows and (run != identity or (r["event"] == "preparing" and any(q["event"] in ("preparing","boot","running","sample") for q in rows))):
            yield rows
            rows = []
        run = identity
        rows.append(r)
    if rows:
        yield rows


def performance(rows):
    """Use per-sample intervals. Never bridge pauses, charger transitions or missing samples."""
    windows = []
    unplugged = []
    previous = start = policy = None
    def finish():
        if start is None or previous is None or start is previous:
            return
        duration = previous["ms"] - start["ms"]
        if duration <= 0:
            return
        drop = start["fields"]["batteryPercent"] - previous["fields"]["batteryPercent"]
        unplugged.append(dict(startMs=start["ms"], elapsedMs=duration, dropPoints=drop,
                              pointsPerHour=round(drop*3600000/duration,2)
                              if duration >= 900000 and drop >= 2 else None))

    for r in rows:
        if r["event"] in {"background", "inactive", "pause", "save", "stopped", "policy",
                          "remoteConnected", "remoteDisconnected", "display"}:
            finish()
            previous = start = None
            if r["event"] == "policy":
                policy = r["fields"]
        if r["event"] != "sample":
            continue
        f = r["fields"]
        dt = f.get("elapsedMs",0)
        if f.get("state") != 1 or f.get("manualPause") or not 0 < dt <= 15000 or f.get("cpuMs",-1) < 0:
            finish()
            previous = start = None
            continue
        if previous:
            old = previous["fields"]
            if abs(r["ms"]-previous["ms"]-dt) > 1000 or any(old.get(k) != f.get(k) for k in
                    ("chargingState","remote","lpm","externalDisplay","width","height","thermal","pressureLevel")):
                finish()
                previous = start = None
        unplugged_now = f.get("chargingState") == 1 and 0 <= f.get("batteryPercent",-1) <= 100
        if start and (not unplugged_now or f["batteryPercent"] > previous["fields"]["batteryPercent"]):
            finish()
            start = None
        if unplugged_now and start is None:
            start = r
        if previous:
            w = dict(ms=r["ms"], elapsedMs=dt, hostCpuCores=round(f["cpuMs"]/dt,3))
            for k in ("thermal","pressureLevel","remote","lpm","brightnessPercent","batteryPercent","availableMiB","metalMiB"):
                if k in f:
                    w[k] = f[k]
            for k in ("cap","spinUs","parkAllowed","reserve","limited"):
                if policy and k in policy:
                    w[k] = policy[k]
            for k in ("frames","irqWake","idleWake"):
                if k in f:
                    w[k+"PerSec"] = round(f[k]*1000/dt,2)
            for k in COUNTERS:
                if k in f and k in old and f[k] >= old[k]:
                    w[k+"PerSec"] = round((f[k]-old[k])*1000/dt,2)
            windows.append(w)
        previous = r
    finish()
    return dict(intervals=windows, unplugged=unplugged)


def analyze(rows):
    events = Counter(r["event"] for r in rows)
    def select(*names):
        return [r for r in rows if r["event"] in names]
    def known(d, keys):
        return {k: d[k] for k in keys if k in d}
    def peak(k, default=0):
        return max((r["fields"][k] for r in rows if k in r["fields"]), default=default)
    def evidence(yes, label, issue=False, failure="failure recorded"):
        return failure if issue else label if yes else "untested"
    totals = Counter()
    for r in select("graphics"):
        for k, v in known(r["fields"], RENDER).items():
            if k in PEAK:
                totals[k] = max(totals[k], v)
            elif k == "firstWarningLine":
                if v and not totals[k]:
                    totals[k] = v
            elif k in ("lastGpuError","lastWarningLine"):
                totals[k] = v
            else:
                totals[k] += v
    samples = select("sample")
    history = select("context", "renderFault", "observation")
    incidents = []
    for fault in select("renderFault", "observation"):
        t = fault["fields"].get("elapsedMs", fault["ms"])
        mask = fault["fields"].get("causeMask", 0)
        context = []
        for p in history:
            f = p["fields"]
            delta = f.get("elapsedMs", p["ms"]) - t
            if abs(delta) <= 5500:
                context.append(dict(offsetMs=delta, **known(f, RENDER + HOST + ["causeMask","watchdogMs"])))
        incidents.append(dict(ms=t, signals=[label for bit, label in CAUSES.items() if mask & bit],
                              context=context, host=[dict(ms=p["ms"], **known(p["fields"], HOST))
                                for p in samples if abs(p["ms"]-t) <= 12000]))
    requests = []
    pending = None
    for r in rows:
        f = r["fields"]
        mode = [f.get("width"), f.get("height")]
        if r["event"] == "displayRequest":
            if pending:
                pending["result"] = "superseded"
            pending = dict(ms=r["ms"], pixels=mode, result="unconfirmed")
            requests.append(pending)
        if pending and r["event"] == "display" and pending["pixels"] == mode:
            pending.update(result="acknowledged", delayMs=r["ms"]-pending["ms"])
            pending = None
    status = []
    for r in select("touch", "sample"):
        n = r["fields"].get("touchStatus", -1)
        if 0 <= n < len(TOUCH) and (not status or status[-1] != TOUCH[n]):
            status.append(TOUCH[n])
    problems = any(peak(k) > 0 for k in ("gpuErrors", "exceptions", "presentErrors", "pipelineFailure", "copyFailures"))
    def outcome(event):
        results = [r["fields"].get("result") for r in select(event)]
        return evidence(0 in results, "succeeded", any(x not in (0,None) for x in results))
    features = {
        "JIT prewarm": outcome("jitResult"),
        "background pause": outcome("backgroundPause"),
        "background save": outcome("backgroundSave"),
        "background resume": outcome("backgroundResume"),
        "Remote input": evidence(peak("remoteInputs"), "host applied input"),
        "Remote audio": evidence(False, "", peak("remoteAudioSkipped"), "audio backlog dropped packets"),
        "compute variants": evidence(peak("computeBuilt") or peak("computeReused"), "built or reused",
                                     peak("computeSkipped"), "dispatch skipped"),
        "screen pipeline archive": evidence(peak("archiveLoaded"), "opened", peak("archiveFallback"),
                                            "normal compilation fallback"),
        "VM startup": evidence(events["running"], "VM started", events["bootFailure"]),
        "guest user mode": evidence(peak("guestUser"), "observed"),
        "timer": evidence(peak("parks"), "park recorded"),
        "WFI": evidence(peak("wfiWaits"), "kernel wait called"),
        "peer acknowledgements": evidence(peak("ackWaits"), "kernel wait called"),
        "battery reserve": evidence(peak("reserve"), "policy activated"),
        "thermal or pressure limit": evidence(peak("limited"), "policy activated"),
        "memory return": evidence(peak("balloonActual", -1) > 0, "guest returned memory",
                                  peak("balloonStalled"), "guest response stalled"),
        "touch helper": status or ["untested"],
        "resize": requests or "untested",
        "Remote": evidence(events["remoteConnected"] or peak("remote"), "connection observed"),
        "network": evidence(peak("tx") and peak("rx"), "frames in both directions",
                            peak("dnsTimeout"), "DNS timeout recorded"),
        "save": evidence(events["saved"], "save completed"),
        "restore": evidence(peak("restored") and events["running"], "VM resumed", events["restoreFailure"]),
        "manual pause": evidence(events["paused"], "paused"),
        "manual resume": evidence(events["resumed"], "resumed"),
        "plan cache": evidence(peak("planReplays"), "cached translation published"),
        "Intel": evidence(peak("tsoTranslations") or peak("apfTranslations"), "mode-specific translation published"),
        "graphics": evidence(peak("presentCompleted"), "present command completed", problems),
    }
    # Keep evidence even when a feature subsequently recovered.
    for r in select("backgroundSave","backgroundResume","backgroundPause","jitResult","backgroundExpiry"):
        if r["event"]=="backgroundExpiry" or r["fields"].get("result",0)!=0:
            events["failed_"+r["event"]] += 1
    return dict(alerts={k[7:]:v for k,v in events.items() if k in {
                  "failed_backgroundSave","failed_backgroundPause","failed_backgroundResume",
                  "failed_jitResult","failed_backgroundExpiry"}}, performance=performance(rows), build=rows[0]["build"], partial=not bool(events["preparing"]), features=features,
                peakCounters={k:peak(k) for k in COUNTERS if any(k in r["fields"] for r in samples)},
                graphicsWindows=sum(r["fields"].get("windows",0) for r in select("graphics")),
                graphics=dict(totals), incidents=incidents,
                failures=[dict(ms=r["ms"], action=r["event"], **known(r["fields"], ["state","durationMs","result"]))
                          for r in select("actionFailure","bootFailure","restoreFailure","superseded")],
                timeline=[dict(ms=r["ms"], event=r["event"], **known(r["fields"], HOST + COUNTERS + ["jitRoute","jitMiB","durationMs","result","snapshotMiB"] +
                    "balloonTarget balloonActual balloonStalled normalPriority reducedPriority parkAllowed spinUs ackMode vcpu ramMiB intel overrideMask mode".split()))
                    for r in select("waitingForJIT","jitResult","backgroundPause","backgroundSave","backgroundResume",
                                    "backgroundExpiry","boot","running","sample","policy","pressureRequest","memoryWarning",
                                    "active","inactive","background","remoteConnected","remoteDisconnected","stopped")])


if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf8") as source:
        print(json.dumps([analyze(rows) for rows in sessions(source)], indent=2))
