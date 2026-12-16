# Requirements and design

## Scope
MVP: CSV import and validation, login, overview, customer, product, geography and delivery analytics.
Later: fine-grained permissions, multiple workspaces, scheduled refresh, predictive CLV.
Non-goals: profit reporting (no cost data), real-time streaming, microservices.

## Architecture
```mermaid
flowchart LR
  UI[Next.js] -->|REST/JSON| API[FastAPI routes] --> S[Services] --> DB[(PostgreSQL)]
  CSV --> ETL[Pandas ETL] --> RAW[(raw schema)] --> STAR[(analytics schema)]
  S --> STAR
```
Routes handle HTTP, services hold business rules, db holds database access.

## ERD
```mermaid
erDiagram
  dim_customers ||--o{ dim_orders : places
  dim_orders ||--o{ fact_order_items : contains
  dim_orders ||--o{ fact_payments : "paid by"
  dim_orders ||--o{ fact_reviews : receives
  dim_products ||--o{ fact_order_items : sold
  dim_sellers ||--o{ fact_order_items : fulfils
  dim_dates ||--o{ dim_orders : purchased
```

## Grain
| Table | One row per |
|---|---|
| fact_order_items | order_id + order_item_id |
| fact_payments | order_id + payment_sequential |
| fact_reviews | review_id + order_id |

Never join two facts directly: aggregate each to order_id first.

## Metric definitions (proposed)
- Revenue: sum of item price, excluding freight; canceled and unavailable orders excluded. Not profit.
- Orders: distinct order_id with the same exclusions.
- AOV: revenue / orders that have items.
- Customers: distinct customer_unique_id among those orders.
- Repeat purchase rate: customers with 2+ such orders / customers.
- Late: delivered date is after the estimated date (compare dates, delivered orders only).

## Limitations to handle in ETL
- customer_id is per order; customer_unique_id identifies the person.
- An order can have several payments and reviews.
- Some delivery dates, categories and review comments are missing.
- Months at the edges of the dataset may be incomplete.
- Delay versus review score is an association, not proof of cause.

## Roadmap
ETL, authentication (with Alembic and app tables), frontend, analytics modules, testing and deployment.
