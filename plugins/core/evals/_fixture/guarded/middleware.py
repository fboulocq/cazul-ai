import os
from urllib.parse import parse_qs, urlparse


def guard(handler_class, invoices_folder):
    """Wraps a handler so /invoice only serves files inside invoices_folder."""
    root = os.path.realpath(invoices_folder)

    class GuardedHandler(handler_class):
        def do_GET(self):
            url = urlparse(self.path)
            if url.path == "/invoice":
                name = parse_qs(url.query).get("file", [""])[0]
                target = os.path.realpath(os.path.join(root, name))
                if os.path.commonpath([root, target]) != root:
                    self._send_json(400, {"error": "Invalid file"})
                    return
            super().do_GET()

    return GuardedHandler
