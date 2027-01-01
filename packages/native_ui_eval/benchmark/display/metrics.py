"""Join application and WindowServer records in mach_absolute_time seconds."""
import math
import statistics

PHASES = ['animate', 'scroll', 'input']


def p95(values):
    return sorted(values)[math.ceil(len(values) * .95) - 1]


def measure(phase, frames):
    start, end = phase['start'], phase['end']
    hz = phase['hz']
    duration = end - start
    usage = phase['usage']
    first, last = usage[0], usage[-1]
    memory = [row[2] / 2**20 for row in usage]
    phase.update(
        cpu_percent=100 * (last[1] - first[1]) / (last[0] - first[0]),
        footprint_mib=statistics.median(memory),
        peak_mib=max(memory),
        callback_hz=len(phase['tick']) / duration,
    )
    col = PHASES.index(phase['workload']) + 1
    # Compare against the last warmup image too. A repeated display sample
    # with identical content does not count towards application FPS.
    changes = [float(b[0]) for a, b in zip(frames, frames[1:])
               if a[col] != b[col] and start <= float(b[0]) < end]
    if not changes:
        raise ValueError(f"No visible changes for {phase['workload']} at {hz} Hz")
    phase['changes'] = changes
    phase['capture_count'] = sum(start <= float(f[0]) < end for f in frames)
    if phase['workload'] == 'input':
        # The status is stationary in between inputs. Reject ambiguous
        # samples rather than pairing a response with the wrong key.
        events = phase['input']
        latency, queue, handler, presentation = [], [], [], []
        for i, event in enumerate(events):
            posted, dispatched = event[:2]
            # Older traces only have post and dispatch times.
            returned = event[2] if len(event) == 3 else None
            if dispatched < posted or (returned is not None and returned < dispatched):
                raise ValueError('Non-monotonic input timestamps')
            limit = events[i+1][0] if i+1 < len(events) else end
            matches = [t for t in changes if dispatched <= t < limit]
            if len(matches) != 1 or (returned is not None and matches[0] < returned):
                continue
            latency.append(1000 * (matches[0] - posted))
            queue.append(1000 * (dispatched - posted))
            if returned is not None:
                handler.append(1e6 * (returned - dispatched))
                presentation.append(1000 * (matches[0] - returned))
        if not latency:
            raise ValueError('No unambiguous key-to-footer responses')
        phase.update(queue_ms=statistics.median(queue),
                     handler_us=statistics.median(handler) if handler else None,
                     presentation_ms=statistics.median(presentation) if presentation else None,
                     latency_ms=latency, median_ms=statistics.median(latency),
                     p95_ms=p95(latency), unmatched=len(events)-len(latency))
    else:
        expected = round(duration * hz)
        gaps = [1000 * (b-a) for a, b in zip(changes, changes[1:])]
        if not gaps:
            raise ValueError('Insufficient displayed frames')
        phase.update(fps=len(changes) / duration, displayed=len(changes),
                     target=expected, missed=max(0, expected-len(changes)),
                     p95_gap_ms=p95(gaps), max_gap_ms=max(gaps))
    return phase


def analyze(log, observations):
    frames = [line.split() for line in observations.splitlines()]
    result = []
    workloads = PHASES
    for line in log.splitlines():
        if not line:
            continue
        key, *values = line.split()
        if key == 'input-only':
            workloads = ['input']
        elif key == 'ready':
            maximum = int(values[-1])
        elif key == 'start':
            hz, workload, start = values
            phase = dict(hz=int(hz), workload=PHASES[int(workload)],
                         start=float(start), tick=[], usage=[], input=[])
        elif key in ('tick', 'usage', 'input'):
            phase[key].append(list(map(float, values)))
        elif key == 'end':
            phase['end'] = float(values[0])
            result.append(measure(phase, frames))
    rates = [60, 120] if maximum >= 120 else [60]
    if [(p['hz'], p['workload']) for p in result] != [(h, w) for h in rates for w in workloads]:
        raise ValueError('Incomplete display benchmark')
    return result


def markdown(report, targets):
    lines = ['# On-screen gallery results', '',
             f"macOS {report['os']}, release builds, {report['seconds']} seconds per phase "
             'after one second of warmup. Each implementation runs in its own process. '
             'The SwiftUI executable contains no Dart or Flutter.', '',
             'FPS counts visible content changes in the captured gallery. '
             'Misses estimate the shortfall against the requested rate. Capture gaps, '
             'coalesced updates and adaptive refresh can all contribute. '
             'The display link drives changes while the display stays in its current mode. '
             'CPU uses 100% per core. Memory shows median and peak sampled physical footprint.', '']
    phases = [(targets[r['name']], p) for r in report['runs'] for p in r['phases']]
    for hz in sorted({p['hz'] for _, p in phases}):
        for workload in PHASES:
            rows = [(n, p) for n, p in phases if p['hz'] == hz and p['workload'] == workload]
            if not rows:
                continue
            lines.extend([f'## {hz} Hz {workload}', ''])
            if workload == 'input':
                lines.extend(['Synthetic space key posted to the app through visible footer change. '
                              'The handler includes synchronous writes. The remaining interval includes deferred work, display scheduling and capture. Stage medians need not sum to the median total.', '',
                              '| App | Matched / posted | Queue ms | Handler µs | After return ms | Total ms | p95 ms | CPU | MiB |',
                              '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |'])
            else:
                lines.extend(['| App | Link Hz | Captures | Changed | FPS | Missed / target | p95 gap ms | CPU | MiB |',
                              '| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |'])
            for name, p in rows:
                if workload == 'input':
                    handler = '—' if p['handler_us'] is None else f"{p['handler_us']:.1f}"
                    after = '—' if p['presentation_ms'] is None else f"{p['presentation_ms']:.2f}"
                    cells = (f"{len(p['latency_ms'])} / {len(p['input'])} | "
                             f"{p['queue_ms']:.2f} | {handler} | {after} | "
                             f"{p['median_ms']:.2f} | {p['p95_ms']:.2f}")
                else:
                    cells = (f"{p['callback_hz']:.1f} | {p['capture_count']} | "
                             f"{p['displayed']} | {p['fps']:.1f} | "
                             f"{p['missed']} / {p['target']} | {p['p95_gap_ms']:.2f}")
                lines.append(f"| {name} | {cells} | {p['cpu_percent']:.1f}% | "
                             f"{p['footprint_mib']:.1f} / {p['peak_mib']:.1f} |")
            lines.append('')
    lines.extend(['[Timing data](display.json) · [Workloads and limitations](../../packages/native_ui_eval/README.md)', ''])
    return '\n'.join(lines)
