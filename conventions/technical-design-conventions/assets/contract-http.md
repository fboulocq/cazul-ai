````markdown
<!-- Structure in English; the content you write, in `Docs language` (skill `ground-rules`, «Language»). Copy the YAML to `docs/contracts/<glossary term, plural>.openapi.yaml`. The values are the ordering example (glossary terms Order, Order line, Customer); replace them with your domain. OpenAPI 3.2.1 (https://spec.openapis.org/oas/v3.2.1.html), errors per RFC 9457 (https://www.rfc-editor.org/rfc/rfc9457). -->
```yaml
openapi: 3.2.1
info:
  title: Orders API
  version: 1.0.0 # Raises with every approved change. A breaking change opens /v2 instead.
servers:
  - url: https://api.example.com/v1
paths:
  /orders:
    post:
      summary: POST /orders # METHOD /path, exactly as a task's Model line cites it
      description: Creates a draft order for a customer.
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/OrderCreate'
            example:
              customerId: 7f9c1a52-3b8e-4c1d-9a41-2d6e5f0b8a10
              discountPercent: '10.00'
              lines:
                - productName: Notebook
                  quantity: 2
                  unitPrice: '12.50'
      responses:
        '201':
          description: Order created.
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
              example:
                id: 0b6e4d3a-5c2f-4e7a-8d19-6a3f1c9e2b74
                customerId: 7f9c1a52-3b8e-4c1d-9a41-2d6e5f0b8a10
                status: draft
                discountPercent: '10.00'
                lines:
                  - productName: Notebook
                    quantity: 2
                    unitPrice: '12.50'
                    lineTotal: '25.00'
                subtotal: '25.00'
                discountAmount: '2.50'
                total: '22.50'
        '422':
          $ref: '#/components/responses/InvalidOrder'
  /orders/{id}:
    get:
      summary: GET /orders/{id}
      description: Returns one order with its lines.
      parameters:
        - name: id
          in: path
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '200':
          description: The order.
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Order'
              example:
                id: 0b6e4d3a-5c2f-4e7a-8d19-6a3f1c9e2b74
                customerId: 7f9c1a52-3b8e-4c1d-9a41-2d6e5f0b8a10
                status: confirmed
                discountPercent: '10.00'
                lines:
                  - productName: Notebook
                    quantity: 2
                    unitPrice: '12.50'
                    lineTotal: '25.00'
                subtotal: '25.00'
                discountAmount: '2.50'
                total: '22.50'
        '404':
          $ref: '#/components/responses/NotFound'
components:
  schemas:
    OrderCreate:
      type: object
      required: [customerId, lines]
      properties:
        customerId:
          type: string
          format: uuid
        discountPercent:
          type: string
          pattern: '^\d{1,3}\.\d{2}$' # decimal(5,2) in the data model
          description: Between 0.00 and 100.00.
        lines:
          type: array
          minItems: 1
          items:
            $ref: '#/components/schemas/OrderLine'
    OrderLine:
      type: object
      required: [productName, quantity, unitPrice]
      properties:
        productName:
          type: string
          maxLength: 120
        quantity:
          type: integer
          minimum: 1
        unitPrice:
          type: string
          pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2) in the data model
          description: Greater than 0.00.
    OrderLineResult:
      allOf:
        - $ref: '#/components/schemas/OrderLine'
        - type: object
          required: [lineTotal]
          properties:
            lineTotal:
              type: string
              pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2)
    Order:
      type: object
      required: [id, customerId, status, discountPercent, lines, subtotal, discountAmount, total]
      properties:
        id:
          type: string
          format: uuid
        customerId:
          type: string
          format: uuid
        status:
          type: string
          enum: [draft, confirmed, cancelled]
        discountPercent:
          type: string
          pattern: '^\d{1,3}\.\d{2}$' # decimal(5,2)
        lines:
          type: array
          items:
            $ref: '#/components/schemas/OrderLineResult'
        subtotal:
          type: string
          pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2)
        discountAmount:
          type: string
          pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2)
        total:
          type: string
          pattern: '^\d{1,10}\.\d{2}$' # decimal(12,2)
    Problem: # RFC 9457 Problem Details; no stack traces or internals (skill `security-baseline`, IO-04)
      type: object
      properties:
        type:
          type: string
          format: uri-reference
        title:
          type: string
        status:
          type: integer
        detail:
          type: string
        instance:
          type: string
          format: uri-reference
  responses:
    InvalidOrder:
      description: The order breaks a rule, as Problem Details.
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/Problem'
          example:
            type: https://api.example.com/problems/invalid-order
            title: Invalid order
            status: 422
            detail: The order needs at least one line.
            instance: /orders
    NotFound:
      description: The order does not exist, as Problem Details.
      content:
        application/problem+json:
          schema:
            $ref: '#/components/schemas/Problem'
          example:
            type: https://api.example.com/problems/order-not-found
            title: Order not found
            status: 404
            detail: There is no order with that id.
            instance: /orders/4d2a9e61-7b3c-4f85-a0e2-91c6d8b5f347
```

---

Last updated: <real edit date>.
````
