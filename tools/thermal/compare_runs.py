#!/usr/bin/env python3
"""Check matched trial conditions and summarize Henge logs without estimating power or guest FPS.
Adapted from stride-praline-2f-ai, Henge PR 204, 42cb34312125aba4f22b049925645d9de4677345.
"""
import argparse
import json
from pathlib import Path
import re

CONDITIONS = (
    'device', 'os', 'guest_os', 'workload', 'scene', 'game_settings', 'resolution',
    'hidpi', 'refresh_hz', 'cpus', 'guest_ram_mb', 'jit_mb', 'brightness', 'charging',
    'case', 'orientation', 'ambient_c', 'start_thermal', 'warmup_seconds',
    'measurement_seconds', 'instrumentation',
)
SAMPLE = re.compile(
    r'\[perf\].*?thermal ([^,]+),.*?sample seconds ([0-9.]+), process CPU % ([0-9.]+), '
    r'GPU frames/s ([0-9.]+), display swaps/s ([0-9.]+), refreshes/s ([0-9.]+), '
    r'thermal ceiling Hz (\d+), CPU thermal level (\d+)'
)


# Current iDream logs report deltas for the whole process. A process
# using several cores can legitimately average over 100% of one core.
ACTIVITY = re.compile(
    r'\[perf\] blocks/s (\d+), GPU frame updates (\d+) in (\d+(?:\.\d+)?)s, '
    r'[^\n]*?thermal (\w+), process CPU ms (\d+)'
    r'(?:, interrupt wakeups (\d+), idle wakeups (\d+))?'
)
DROP = re.compile(
    r'\[\s*(\d+(?:\.\d+)?)ms\]\[power\] unplugged device drop '
    r'(\d{1,3}) points in (\d{1,8}):([0-5]\d)$', re.M
)


def current_activity(text):
    duration = wake_duration = 0.0
    cpu_ms = frames = interrupts = idle = count = 0
    for _, updates, elapsed, _, cpu, irq, wakes in ACTIVITY.findall(text):
        dt = float(elapsed)
        if not 0 < dt <= 15:
            continue
        duration += dt
        count += 1
        cpu_ms += int(cpu)
        frames += int(updates)
        if irq and wakes:
            wake_duration += dt
            interrupts += int(irq)
            idle += int(wakes)

    # Each report includes the entire interval. Replace earlier samples
    # from that interval, and keep distinct intervals after a reset.
    intervals = []
    previous = None
    for stamp, points, minutes, seconds in DROP.findall(text):
        end = float(stamp) / 1000
        elapsed = 60 * int(minutes) + int(seconds)
        drop = int(points)
        if elapsed < 60 or drop > 100:
            continue
        start = end - elapsed
        if (previous is not None and abs(start - previous) < 2
                and elapsed > intervals[-1]['seconds'] and drop >= intervals[-1]['points']):
            intervals.pop()
        intervals.append(dict(seconds=elapsed, points=drop))
        previous = start
    return dict(samples=count, seconds=duration,
                cpu_percent=cpu_ms / (10 * duration) if duration else None,
                frame_updates_per_second=frames / duration if duration else None,
                wakeup_seconds=wake_duration,
                interrupt_wakeups_per_second=interrupts / wake_duration if wake_duration else None,
                idle_wakeups_per_second=idle / wake_duration if wake_duration else None,
                unplugged_device_intervals=intervals)


def parse_log(text):
    text = '\n'.join(line for line in text.splitlines() if '[prev]' not in line)

    def last(pattern):
        rows = re.findall(pattern, text, re.M)
        return rows[-1] if rows else None

    samples = []
    for row in SAMPLE.findall(text):
        try:
            seconds, cpu, frames, swaps, refreshes = map(float, row[1:6])
        except ValueError:
            continue
        if seconds > 0:
            samples.append(dict(seconds=seconds, thermal=row[0], cpu_percent=cpu,
                                gpu_frames_per_second=frames, display_swaps_per_second=swaps,
                                refreshes_per_second=refreshes, ceiling_hz=int(row[6]), cpu_level=int(row[7])))
    duration = sum(s['seconds'] for s in samples)
    averages = {k: sum(s[k]*s['seconds'] for s in samples)/duration if duration else None
                for k in ('cpu_percent', 'gpu_frames_per_second', 'display_swaps_per_second', 'refreshes_per_second')}
    return {
        'session_activity': current_activity(text),
        'custom_source': last(r'\[boot\] custom source: ([0-9a-f]+)'),
        'engine': last(r'\[boot\] build\s*:\s*.*?\) ([0-9a-f]+) built'),
        'screen': last(r'\[session\] screen (\d+x\d+) retina (true|false)'),
        'jit_cache': last(r'jit-cache:.*used=([\d.]+)MiB.*full_flushes=(\d+)'),
        'frame_presented': last(r'^frame-presented: (.*)$'),
        'gpu_execution': last(r'^hengevm: gpu-execution: (.*)$'),
        'task_wakeups': last(r'^task-wakeups: (.*)$'),
        'thermal_transitions': re.findall(r'\[ *([\d.]+)ms\]\[session\] thermal state: (.*)', text),
        'panic': bool(re.search(r'guest reported a panic|panic\(cpu|unmapped read:', text)),
        'sample_seconds': duration, 'samples': samples, 'time_weighted': averages,
        'game_average_fps': None, 'game_low1_fps': None, 'gpu_active_utilization': None,
        'cpu_gpu_power_watts': None, 'energy_per_displayed_frame_joules': None,
    }


def compare(before, after):
    a, b = before['conditions'], after['conditions']
    missing = [k for k in CONDITIONS if a.get(k) in (None, '') or b.get(k) in (None, '')]
    different = [k for k in CONDITIONS if k not in missing and a[k] != b[k]]
    return dict(controlled_comparison=not missing and not different,
                missing_conditions=missing, different_conditions=different,
                before=before, after=after,
                conclusion='Matched metadata alone cannot establish efficiency. Compare repeated measurements.')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('before', type=Path)
    parser.add_argument('after', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    runs = []
    for path in (args.before, args.after):
        data = json.loads(path.read_text())
        data['log_summary'] = parse_log((path.parent / data['log']).read_text(errors='replace'))
        runs.append(data)
    result = compare(*runs)
    args.output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({k: result[k] for k in ('controlled_comparison', 'missing_conditions', 'different_conditions')}))
    return 0 if result['controlled_comparison'] else 2


if __name__ == '__main__':
    raise SystemExit(main())
