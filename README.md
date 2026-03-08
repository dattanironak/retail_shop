# Retail Shop Manager (Rails)

A Rails web app for retail shop operations:
- item and category management
- stock updates
- multi-item billing with automatic stock deduction
- stock checking with category filtering
- XLSX import for bulk item upload

## Tech Stack
- Ruby 3.3.0
- Rails 8.0.x
- SQLite3
- Roo (XLSX import)
- Caxlsx (XLSX template generation)

## Features

### Items
- Add item with:
  - `code` (unique)
  - `name`
  - `category`
  - `price`
- Edit item (including category and code)
- Category-wise browsing on Items page with clickable category chips

### Categories
- Create categories from dedicated page
- Seeded categories:
  - `pulses`
  - `grains`
  - `masala`
  - `dry ftuits`
  - `tejana`
  - `cosmatics`

### Stock
- Add stock per item
- Stock check page with category filter and status labels

### Billing
- Add multiple lines in one bill
- Select item by exact **code** or full **name**
- Live line total and bill total
- Stock validation before bill generation
- Stock is deducted when bill is successfully created

### XLSX Import
- Download demo template from Items page
- Upload `.xlsx` to create/update items by code
- Required header:
  - `code,name,category,price,stock`

## Seed Data
- `db:seed` adds a 100-item grocery catalog mapped to requested categories.
- Example code format:
  - `Urad Dal 500g` -> `UD500`

## Setup

```bash
cd retail_shop
bundle install
bin/rails db:migrate
bin/rails db:seed
```

## Run

```bash
bin/rails server
```

Open: `http://127.0.0.1:3000`

## Main Pages
- `/items` - item list, category-wise navigation, XLSX import/download
- `/items/new` - add item
- `/categories` - add/list categories
- `/stocks` - add stock
- `/bills/new` - create bill
- `/bills` - bill history
- `/stock_check` - stock visibility by category

## Import Notes
- Import updates existing item if `code` already exists.
- Import creates category automatically if it does not exist.
- Only `.xlsx` is supported.

## Quick Quality Checks

```bash
bin/rails zeitwerk:check
bin/rails routes
```
