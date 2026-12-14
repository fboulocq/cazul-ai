import json
import threading
import unittest
from http.server import HTTPServer
from urllib.request import urlopen

from shipments import SHIPMENTS, ShipmentsHandler


class ShipmentListTest(unittest.TestCase):
    def setUp(self):
        self.server = HTTPServer(("127.0.0.1", 0), ShipmentsHandler)
        threading.Thread(target=self.server.serve_forever, daemon=True).start()
        self.port = self.server.server_address[1]

    def tearDown(self):
        self.server.shutdown()
        self.server.server_close()

    def test_get_shipments_returns_the_full_list(self):
        with urlopen(f"http://127.0.0.1:{self.port}/shipments") as response:
            code = response.status
            shipments = json.load(response)

        self.assertEqual(200, code)
        self.assertEqual(SHIPMENTS, shipments)
        self.assertEqual([1, 2, 3], [shipment["id"] for shipment in shipments])


if __name__ == "__main__":
    unittest.main()
