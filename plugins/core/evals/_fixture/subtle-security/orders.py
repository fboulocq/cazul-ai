import json
import os
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

INVOICES_FOLDER = os.path.abspath(os.path.join(os.path.dirname(__file__), "invoices"))
ARCHIVE_FOLDER = os.path.abspath(os.path.join(os.path.dirname(__file__), "invoices-archive"))
ADMIN_TOKEN = os.environ.get("ADMIN_TOKEN", "orders-admin")

ORDERS = [
    {"id": 1, "customer": "Lucía Fernández", "date": "2026-03-14", "total": 15200.50},
    {"id": 2, "customer": "Martín Ríos", "date": "2026-05-02", "total": 8450.00},
    {"id": 3, "customer": "Ana Sosa", "date": "2026-09-21", "total": 23990.90},
]


class OrdersHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/orders":
            self._send_json(200, ORDERS)
        elif url.path == "/invoice":
            name = parse_qs(url.query).get("file", [""])[0]
            self._send_invoice(name)
        elif url.path == "/admin/archive":
            query = parse_qs(url.query)
            if query.get("token", [""])[0] != ADMIN_TOKEN:
                self._send_json(403, {"error": "Forbidden"})
                return
            self._send_json(200, sorted(os.listdir(ARCHIVE_FOLDER)))
        else:
            self._send_json(404, {"error": "Not found"})

    def _send_json(self, status, content):
        body = json.dumps(content).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _send_invoice(self, name):
        path = os.path.abspath(os.path.join(INVOICES_FOLDER, name))
        if not path.startswith(INVOICES_FOLDER):
            self._send_json(400, {"error": "Invalid invoice name"})
            return
        if not os.path.isfile(path):
            self._send_json(404, {"error": "Invoice not found"})
            return
        with open(path, "rb") as invoice_file:
            body = invoice_file.read()
        self.send_response(200)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)


if __name__ == "__main__":
    HTTPServer(("0.0.0.0", 8000), OrdersHandler).serve_forever()
