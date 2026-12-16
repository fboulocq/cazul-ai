````markdown
<!-- Structure in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). Copy the YAML to `docs/contracts/<glossary term, plural>.asyncapi.yaml`. The values are the ordering example (glossary terms Order, Order line); replace them with your domain. AsyncAPI 3.1.0 (https://www.asyncapi.com/docs/reference/specification/v3.1.0). -->
```yaml
asyncapi: 3.1.0
info:
  title: Order events
  version: 1.0.0 # Raises with every approved change. A breaking change opens a new channel address (orders.v2.confirmed) instead.
channels:
  orderConfirmed:
    address: orders.v1.confirmed
    messages:
      orderConfirmed:
        $ref: '#/components/messages/OrderConfirmed'
operations:
  publishOrderConfirmed:
    action: send
    summary: Publishes orders.v1.confirmed # the channel address, as a task's Model line cites it
    channel:
      $ref: '#/channels/orderConfirmed'
components:
  messages:
    OrderConfirmed:
      name: OrderConfirmed
      summary: An order was confirmed by its customer.
      payload:
        type: object
        required: [orderId, customerId, total, lines, confirmedAt]
        properties:
          orderId:
            type: string
            format: uuid
          customerId:
            type: string
            format: uuid
          total:
            type: string
            pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2) in the data model
          lines:
            type: array
            minItems: 1
            items:
              type: object
              required: [productName, quantity, unitPrice]
              properties:
                productName:
                  type: string
                quantity:
                  type: integer
                  minimum: 1
                unitPrice:
                  type: string
                  pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2)
                  description: Greater than 0.00.
          confirmedAt:
            type: string
            format: date-time # UTC
      examples:
        - name: TwoNotebooks
          payload:
            orderId: 0b6e4d3a-5c2f-4e7a-8d19-6a3f1c9e2b74
            customerId: 7f9c1a52-3b8e-4c1d-9a41-2d6e5f0b8a10
            total: '22.50'
            lines:
              - productName: Notebook
                quantity: 2
                unitPrice: '12.50'
            confirmedAt: '2026-12-09T14:30:00Z'
```

---

Last updated: <real edit date>.
````
