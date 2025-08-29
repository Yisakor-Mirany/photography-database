
# Photography Business Database

SQL implementation of a photography business database with schema, sample data, queries, and views. Built for MySQL 8+.

## Files
- `schema.sql` — Creates the database, tables, keys, constraints, and indexes.
- `data.sql` — Inserts sample data to test functionality.
- `views.sql` — Creates commonly used views (upcoming bookings, revenue by service, outstanding invoices).
- `queries.sql` — Example queries with joins and aggregations.
- `README.md` — This file.

## How to Run (MySQL Workbench or CLI)
1. Run `schema.sql`
2. Run `data.sql`
3. Run `views.sql`
4. (Optional) Explore with `queries.sql`

> The database name is `photography_business`. All scripts use `USE photography_business;` after creation.

## Design Overview
- **Clients** book **Bookings**, which are assigned to **Photographers** and optionally a **Location**.
- **Services** are attached to **Bookings** through `booking_services` (many-to-many with quantity & snapshotted price).
- Each **Booking** can have one **Invoice** and zero or more **Payments**.
- **Photos** are attached to **Bookings** and can be tagged via `tags` and `photo_tags`.

### Constraints & Indexes
- Natural uniqueness on emails for `clients` and `photographers`.
- Foreign keys with sensible `ON DELETE` actions (cascade for line items; restrict for master records).
- Check constraints on monetary and numeric fields (MySQL 8+).
- Indexes on `session_datetime`, `status`, dates, and common lookup fields.

## Example Use Cases
- **Upcoming schedule:** `SELECT * FROM v_upcoming_bookings;`
- **Service performance:** `SELECT * FROM v_revenue_by_service;`
- **A/R follow-up:** `SELECT * FROM v_outstanding_invoices;`

## Presentation Pointers
- Show EER diagram → explain table roles and relationships.
- Demo `v_upcoming_bookings` + monthly revenue and top services.
- Lessons learned: normalization vs. practicality, pricing snapshot in `booking_services`, invoice/payment alignment.

## Notes
- Sample data covers completed, scheduled, canceled bookings; a mix of paid and unpaid invoices; and tagged photos.
- Adjust statuses, tax, discounts as needed to match your real policies.
