from ipaddress import ip_network
from itertools import combinations
import json
from pathlib import Path
import unittest


class Design(unittest.TestCase):
    data = json.loads(Path("networks.json").read_text())
    subnets = list(data["subnets"].values())

    def test_ranges(self):
        parent = ip_network(self.data["vpc"])
        self.assertTrue(parent.is_private)
        for item in self.subnets:
            net = ip_network(item["cidr"])
            self.assertTrue(net.subnet_of(parent))
            self.assertTrue(16 <= net.prefixlen <= 28)

    def test_overlap(self):
        for a, b in combinations(self.subnets, 2):
            self.assertFalse(ip_network(a["cidr"]).overlaps(ip_network(b["cidr"])))

    def test_zones(self):
        self.assertEqual(sorted(s["index"] for s in self.subnets), [0, 1])
