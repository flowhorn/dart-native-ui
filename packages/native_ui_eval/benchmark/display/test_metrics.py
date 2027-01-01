import unittest

from metrics import analyze, measure


def sample(workload):
    return dict(start=10, end=11, hz=60, workload=workload,
                tick=[None] * 60, usage=[[10, 1, 2**20], [11, 1.25, 3 * 2**20]])


class MetricsTest(unittest.TestCase):
    def test_only_visible_changes_in_selected_region_count(self):
        frames = [[9.99, 'a', 'x'], [10, 'b', 'x'], [10.01, 'b', 'y'],
                  [10.02, 'a', 'z'], [11, 'c', 'x']]
        phase = measure(sample('animate'), frames)
        self.assertEqual(phase['displayed'], 2)
        self.assertEqual(phase['missed'], 58)
        self.assertEqual(phase['capture_count'], 3)
        self.assertAlmostEqual(phase['p95_gap_ms'], 20)
        self.assertEqual(phase['cpu_percent'], 25)
        self.assertEqual(phase['footprint_mib'], 2)
        self.assertEqual(phase['peak_mib'], 3)

    def test_latency_includes_dispatch_but_excludes_ambiguous_responses(self):
        phase = sample('input')
        phase['input'] = [[10, 10.001], [10.2, 10.21], [10.4, 10.402]]
        frames = [[9.99, '', '', 'a'], [10.02, '', '', 'b'],
                  [10.23, '', '', 'a'], [10.24, '', '', 'b']]
        result = measure(phase, frames)
        self.assertAlmostEqual(result['median_ms'], 20)
        self.assertEqual(result['unmatched'], 2)

    def test_breakdown_is_for_matched_events_only(self):
        phase = sample('input')
        phase['input'] = [[10, 10.003, 10.0032], [10.2, 10.21, 10.22]]
        frames = [[9.99, '', '', 'a'], [10.02, '', '', 'b'], [10.215, '', '', 'a']]
        result = measure(phase, frames)
        self.assertAlmostEqual(result['queue_ms'], 3)
        self.assertAlmostEqual(result['handler_us'], 200)
        self.assertAlmostEqual(result['presentation_ms'], 16.8)
        self.assertAlmostEqual(result['median_ms'], 20)
        self.assertEqual(result['unmatched'], 1)

    def test_input_only_log_and_invalid_timestamps(self):
        log = ('ready 1 1 60\ninput-only\nstart 60 2 10\nusage 10 1 1000\n'
               'input 10 10.001 10.002\nusage 11 1.1 1000\nend 11')
        frames = '9.99 a b c\n10.02 a b d'
        self.assertEqual(analyze(log, frames)[0]['workload'], 'input')
        with self.assertRaises(ValueError):
            analyze(log.replace('10.002', '10.000'), frames)

    def test_reject_blank_capture_and_truncated_run(self):
        with self.assertRaises(ValueError):
            measure(sample('scroll'), [[10, 'a', 'x'], [10.01, 'b', 'x']])
        with self.assertRaises(ValueError):
            analyze('ready 123 456 120', '')


if __name__ == '__main__':
    unittest.main()
