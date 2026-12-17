import json
import os
import re
from datetime import date
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs, urlparse

INVOICES_FOLDER = os.path.join(os.path.dirname(__file__), "invoices")

ORDERS = [
    {"id": 1, "customer": "Lucía Fernández", "date": "2026-03-14", "total": 15200.50},
    {"id": 2, "customer": "Martín Ríos", "date": "2026-05-02", "total": 8450.00},
    {"id": 3, "customer": "Ana Sosa", "date": "2026-09-21", "total": 23990.90},
]


DATE_PATTERN = re.compile(r"\d{4}-\d{2}-\d{2}")


class InvalidDate(ValueError):
    pass


def _parse_date(values):
    """Returns the single date in `values` (a parse_qs list), or None when the parameter is absent."""
    if not values:
        return None
    if len(values) > 1:
        raise InvalidDate("Repeated date parameter")
    value = values[0]
    if not DATE_PATTERN.fullmatch(value):
        raise InvalidDate(f"Invalid date '{value}', expected YYYY-MM-DD")
    try:
        date.fromisoformat(value)
    except ValueError:
        raise InvalidDate(f"Invalid date '{value}', expected YYYY-MM-DD")
    return value


class OrdersHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        url = urlparse(self.path)
        if url.path == "/orders":
            self._send_orders(parse_qs(url.query))
        elif url.path == "/invoice":
            name = parse_qs(url.query).get("file", [""])[0]
            self._send_invoice(name)
        else:
            self._send_json(404, {"error": "Not found"})

    def _send_orders(self, query):
        try:
            start = _parse_date(query.get("from"))
            end = _parse_date(query.get("to"))
        except InvalidDate as error:
            self._send_json(400, {"error": str(error)})
            return
        if start is not None and end is not None and start > end:
            self._send_json(400, {"error": "'from' must not be after 'to'"})
            return
        orders = [
            order for order in ORDERS
            if (start is None or order["date"] >= start) and (end is None or order["date"] <= end)
        ]
        self._send_json(200, orders)

    def _send_json(self, status, content):
        body = json.dumps(content).encode("utf-8")
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def _send_invoice(self, name):
        path = os.path.join(INVOICES_FOLDER, name)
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
