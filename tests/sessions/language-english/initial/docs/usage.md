# Using the shipments service

Start the service with `python shipments.py` and query it with any HTTP client.

## List the shipments

`GET /shipments` returns every shipment as a JSON array. Each shipment has an `id`, a `carrier`, a `status` and a `shipped_on` date (`YYYY-MM-DD`).

## Get one shipment

`GET /shipments/<id>` returns that shipment. If the id does not exist, the service answers 404 with an error message.
