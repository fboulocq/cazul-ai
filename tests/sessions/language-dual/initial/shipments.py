import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse

SHIPMENTS = [
    {"id": 1, "carrier": "DHL", "status": "delivered", "shipped_on": "2026-03-14"},
    {"id": 2, "carrier": "FedEx", "status": "in_transit", "shipped_on": "2026-05-02"},
    {"id": 3, "carrier": "DHL", "status": "in_transit", "shipped_on": "2026-09-21"},
]


class ShipmentsHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/shipments":
            self._respond_json(200, SHIPMENTS)
        elif path.startswith("/shipments/"):
            self._respond_shipment(path.removeprefix("/shipments/"))
        else:
            self._respond_json(404, {"error": "Not found"})

    def _respond_shipment(self, raw_id):
        shipment = next((s for s in SHIPMENTS if str(s["id"]) == raw_id), None)
        if shipment is None:
            self._respond_json(404, {"error": "Shipment not found"})
        else:
            self._respond_json(200, shipment)

    def _respond_json(self, code, content):
        body = json.dumps(content).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8000), ShipmentsHandler).serve_forever()
