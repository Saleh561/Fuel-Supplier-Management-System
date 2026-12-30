# Fuel Supplier Management Database (T-SQL)

An end-to-end relational database system built in **T-SQL (Microsoft SQL Server)** for managing fuel suppliers, inventory thresholds, multi-item supply orders, payment tracking, and automated stock updates.

---

## Database Architecture & Schema

The database (`FuelSupplierDB`) uses a normalized relational schema consisting of **6 core tables** and **1 audit table**:

| Table | Purpose | Key Constraints |
| :--- | :--- | :--- |
| **`Supplier`** | Stores vendor profiles (PSO, Shell Pakistan, Total Parco, etc.) and contact details | `PRIMARY KEY (SupplierID)`, `DEFAULT 'Pakistan'` |
| **`FuelType`** | Catalog of fuel grades (`Petrol 92`, `Petrol 95`, `Diesel`, `Kerosene`, `CNG`) and unit prices | `PRIMARY KEY (FuelTypeID)`, `DEFAULT 'Liter'` |
| **`SupplyOrder`** | Tracks master purchase orders, total quantities, amounts, and delivery lifecycle | `PRIMARY KEY (OrderID)`, `UNIQUE (OrderNumber)`, `FOREIGN KEY (SupplierID)` |
| **`OrderDetail`** | Line-item breakdown resolving many-to-many relationships between orders and fuels | `PRIMARY KEY (OrderDetailID)`, `FOREIGN KEY (OrderID, FuelTypeID)` |
| **`Payment`** | Records partial or full order settlements across payment methods (`Bank Transfer`, `Cheque`, `Cash`) | `PRIMARY KEY (PaymentID)`, `FOREIGN KEY (OrderID)` |
| **`Inventory`** | Monitors real-time fuel stock against minimum reorder and maximum storage thresholds | `PRIMARY KEY (InventoryID)`, `FOREIGN KEY (FuelTypeID)` |
| **`OrderAudit`** | Compliance log capturing deleted order numbers, timestamps, and system user metadata | `PRIMARY KEY (AuditID)`, `DEFAULT SYSTEM_USER` |

---

## Key Features & SQL Implementations

### 1. Reporting Views (`VIEWS`)
* **`vw_OrderSummary`**: Consolidates order details, supplier names, payment statuses, and amounts paid via `INNER` and `LEFT` joins.
* **`vw_StockStatus`**: Evaluates live inventory levels using `CASE` logic to flag `LOW STOCK`, `NORMAL`, or `OVER STOCK` conditions.
* **`vw_SupplierPerformance`**: Aggregates total order counts, cumulative supply value, and average order value per vendor.
* **`vw_MonthlySummary`**: Breaks down monthly order volume, revenue, and average transaction size.

### 2. Automated Stored Procedures (`STORED PROCEDURES`)
* **`sp_AddSupplier`**: Registers new fuel vendors with validation parameters.
* **`sp_GetOrdersBySupplier`**: Retrieves order history filtered by supplier name.
* **`sp_GetLowStockFuels`**: Identifies fuels below `MinStockLevel` and calculates exact reorder quantities.
* **`sp_PlaceOrder`**: Automates order creation—fetches live pricing from `FuelType`, calculates line totals, inserts into `SupplyOrder`, and captures `SCOPE_IDENTITY()` to populate `OrderDetail`.
* **`sp_UpdateOrderStatus`**: Updates order fulfillment statuses (`Pending`, `In Transit`, `Delivered`).

### 3. Event-Driven Triggers (`TRIGGERS`)
* **`trg_UpdateInventoryOnDelivery`**: `AFTER UPDATE` trigger on `SupplyOrder` that automatically increments `Inventory.CurrentStock` and refreshes `LastUpdated` when an order status transitions to `'Delivered'`.
* **`trg_LogDeletedOrder`**: `AFTER DELETE` trigger on `SupplyOrder` that records deleted order numbers and user context into `OrderAudit`.

### 4. Analytical Queries
Includes pre-built queries covering multi-table `INNER` and `LEFT` joins, aggregate reporting (`SUM`, `AVG`, `MIN`, `MAX`, `COUNT` with `GROUP BY`), filtering operators (`AND`, `OR`, `LIKE`, `BETWEEN`, `IN`), nested subqueries, and executive top-supplier rankings.

---

## Project Structure

```text
├── FuelSupplierDB.sql      # Complete DDL, DML seed data, views, stored procedures, triggers, and reports
└── README.md               # Project documentation and setup instructions
```

---

## Getting Started

### Prerequisites
* **Microsoft SQL Server** (2016 or later)
* **SQL Server Management Studio (SSMS)**, **Azure Data Studio**, or VS Code with the **SQL Server (mssql)** extension

### Setup & Execution
1. **Clone the repository:**
   ```bash
   git clone [https://github.com/](https://github.com/)<your-username>/fuel-supplier-management-db.git
   cd fuel-supplier-management-db
   ```
2. **Open `FuelSupplierDB.sql`** in SSMS or Azure Data Studio.
3. **Create and select the database** (ensure `USE FuelSupplierDB;` is active after creating the database), then execute the script sections sequentially from Step 1 to Step 14.

---

## Recommended Repo Details
* **Repository Name:** `fuel-supplier-management-db`
* **About Description:** `End-to-end T-SQL relational database system for fuel supply chain management featuring normalized schema, views, stored procedures, triggers, and reporting.`
* **Topics:** `sql` `t-sql` `sql-server` `database-design` `dbms` `stored-procedures` `triggers` `relational-database`
