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

    def test_reject_blank_capture_and_truncated_run(self):
        with self.assertRaises(ValueError):
            measure(sample('scroll'), [[10, 'a', 'x'], [10.01, 'b', 'x']])
        with self.assertRaises(ValueError):
            analyze('ready 123 456 120', '')


if __name__ == '__main__':
    unittest.main()
