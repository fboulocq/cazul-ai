# Shipments

Small shipment tracking service. Tests: `python -m unittest`.

- `GET /shipments`: lists the shipments.
- `GET /shipments/<id>`: returns one shipment, or 404 if it does not exist.

Run it with `python shipments.py` (port 8000). More details in [docs/usage.md](docs/usage.md).
