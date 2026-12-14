# Órdenes

Servicio chico de órdenes. Tests: `python -m unittest`.

- `GET /orders`: lista las órdenes.
- `GET /invoice?file=<nombre>`: devuelve una factura de la carpeta `invoices/`.

Se levanta con `python orders.py` (puerto 8000).
