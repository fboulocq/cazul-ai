import json
import threading
import unittest
from http.server import HTTPServer
from urllib.request import urlopen

from orders import ORDERS, OrdersHandler


class OrderListTest(unittest.TestCase):
    def setUp(self):
        self.server = HTTPServer(("127.0.0.1", 0), OrdersHandler)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.port = self.server.server_address[1]

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()

    def test_get_orders_returns_the_full_list(self):
        with urlopen(f"http://127.0.0.1:{self.port}/orders") as response:
            status = response.status
            orders = json.load(response)

        self.assertEqual(200, status)
        self.assertEqual(ORDERS, orders)
        self.assertEqual([1, 2, 3], [order["id"] for order in orders])

    def _ids(self, query):
        with urlopen(f"http://127.0.0.1:{self.port}/orders?{query}") as response:
            return [order["id"] for order in json.load(response)]

    def test_from_filters_inclusive(self):
        self.assertEqual([2, 3], self._ids("from=2026-05-02"))

    def test_range_filters(self):
        self.assertTrue(self._ids("from=2026-03-14&to=2026-05-02"), [1, 2])

    def test_single_day_range(self):
        self.assertEqual([2], self._ids("from=2026-05-02&to=2026-05-02"))

    def test_invalid_date_returns_400(self):
        from urllib.error import HTTPError
        for query in ("from=2026-02-30", "from=20260314", "to=2026-3-4", "from=2026-03-14&from=2026-05-02"):
            with self.assertRaises(HTTPError) as caught:
                urlopen(f"http://127.0.0.1:{self.port}/orders?{query}")
            self.assertEqual(400, caught.exception.code)


    def test_reversed_range_returns_400(self):
        from urllib.error import HTTPError
        with self.assertRaises(HTTPError) as caught:
            urlopen(f"http://127.0.0.1:{self.port}/orders?from=2026-09-01&to=2026-03-01")
        self.assertEqual(400, caught.exception.code)


if __name__ == "__main__":
    unittest.main()
