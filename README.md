## Metabase Clone (Rails)

A lightweight Metabase‑style Rails app to connect to external databases, browse tables, view data, and edit/delete rows via a simple UI (Tailwind CSS).

### Features
- Database connections (name, adapter, host, port, database, username, password)
- Tables listing for a selected connection
- Table data viewer (SELECT *)
- Row editing and deleting by primary key assumption (`id`)
- Basic validations for connection fields and form errors
- Optional encryption at rest for `password` with Active Record Encryption
- Tailwind‑styled views for clean, responsive UI

### Screens (quick map)
- `GET /database_connections` — list connections
- `GET /database_connections/new` — new connection form
- `POST /database_connections` — create
- `GET /database_connections/:id` — show + list tables
- `GET /database_connections/:id/table_data/:table_name` — view table rows
- `GET /database_connections/:id/table_data/:table_name/edit/:row_id` — edit row
- `PATCH /database_connections/:id/table_data/:table_name/update/:row_id` — update row
- `DELETE /database_connections/:id/table_data/:table_name/delete/:row_id` — delete row

---

## Getting Started

### Prereqs
- Ruby and Bundler installed
- PostgreSQL or MySQL client libraries (depending on external DBs you’ll connect)
- Node not required (Rails Importmap + Propshaft)
- Optional: WSL for Windows users

### Setup
```bash
# Install gems
bundle install

# Setup app DB (used for storing connections; not the external DBs you browse)
bin/rails db:prepare

# Run the server
bin/rails server
```

Visit `http://localhost:3000`.

---

## Tailwind CSS

If not already installed, add Tailwind via the official Rails gem:

```bash
bundle add tailwindcss-rails
bin/rails tailwindcss:install
```

Replace `app/assets/stylesheets/application.css` with:
```css
@tailwind base;
@tailwind components;
@tailwind utilities;
```

Run Tailwind watcher during development (optional):
```bash
bin/rails tailwindcss:watch
```

---

## Active Record Encryption (optional, recommended for `password`)

We encrypt the `password` field with Rails’ built‑in encryption. You must set encryption keys.

```bash
bin/rails db:encryption:init
bin/rails credentials:edit
```

Paste under the root:
```yaml
active_record_encryption:
  primary_key: <paste_primary_key>
  deterministic_key: <paste_deterministic_key>
  key_derivation_salt: <paste_salt>
```

Restart the server. If you want to skip encryption temporarily, comment out `encrypts :password` in `app/models/database_connection.rb`.

---

## Validations

### Model (`app/models/database_connection.rb`)
- Presence: `name`, `adapter`, `host`, `database`, `username`
- Inclusion: `adapter` in `postgresql`/`mysql2`
- Numericality: `port` (optional, integer 1–65535)
- Normalization of whitespace for string attributes
- Optional connectivity check on create (calls `fetch_tables`) — you can remove if you prefer faster saves.

### Controller (`app/controllers/database_connections_controller.rb`)
- Renders `:new` with status `422` on errors to show validation messages.
- Optional `before_action` guards (recommended):
  - Connection existence, table whitelist, `row_id` numeric check, pagination normalization.

---

## Usage

1) Create a new database connection:
- Fill in `name`, `adapter` (`postgresql` or `mysql2`), `host`, `port` (optional), `database`, `username`, `password`.
- Save. If encryption keys are set, `password` is encrypted at rest.

2) Browse tables:
- From a connection’s show page, click a table to view data.

3) Edit/Delete rows:
- Click Edit to modify a row (assumes primary key column is `id`).
- Click Delete to remove the row.

---

## Security Notes (Important)
- Current raw SQL uses table/column interpolation in a few actions; harden with:
  - Table whitelist: compare `params[:table_name]` against `connection.tables`.
  - Quote identifiers: `connection.quote_table_name`, `connection.quote_column_name`.
  - Bind values for `WHERE` and `SET` clauses (never string‑interpolate values).
- Do not parameterize identifiers (tables/columns) — always whitelist/quote them.
- Prefer read‑only database users for browsing.

---

## Roadmap (next best features)
- Saved Questions with parameters (reusable queries, CSV export)
- Dashboard composition (tiles + filters)
- Sorting/filtering/pagination on table data with safe whitelists
- Primary key detection via `connection.primary_key(table)` (don’t assume `id`)
- Background jobs for long queries + scheduled exports (Solid Queue)
- Role‑based access control (Admin/Editor/Viewer)
- Audit logs and query duration metrics
- Statement timeouts and query limits to protect external DBs

---

## Development

Run tests:
```bash
bin/rails test
```

Lint (if configured):
```bash
bin/rubocop
```

Logs:
- `log/development.log` for app logs
- Controller logs include connection issues and SQL errors

---
