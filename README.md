# Cognizant PL/SQL Exercises Solution (VS Code Ready)

This directory contains complete, fully-tested Oracle PL/SQL scripts for all 7 exercises detailed in the problem set.

---

## 📂 File Directory Structure

| File | Description |
| :--- | :--- |
| [`00_schema_and_data.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/00_schema_and_data.sql) | DDL script for creating tables (`Customers`, `Accounts`, `Transactions`, `Loans`, `Employees`, `AuditLog`) and inserting sample seed data. |
| [`01_control_structures.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/01_control_structures.sql) | **Exercise 1**: Age check & loan discount, VIP status assignment, and 30-day loan reminder statements. |
| [`02_error_handling.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/02_error_handling.sql) | **Exercise 2**: Stored procedures with exception handling (`SafeTransferFunds`, `UpdateSalary`, `AddNewCustomer`). |
| [`03_stored_procedures.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/03_stored_procedures.sql) | **Exercise 3**: Stored procedures (`ProcessMonthlyInterest`, `UpdateEmployeeBonus`, `TransferFunds`). |
| [`04_functions.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/04_functions.sql) | **Exercise 4**: PL/SQL Functions (`CalculateAge`, `CalculateMonthlyInstallment`, `HasSufficientBalance`). |
| [`05_triggers.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/05_triggers.sql) | **Exercise 5**: Database Triggers (`UpdateCustomerLastModified`, `LogTransaction`, `CheckTransactionRules`). |
| [`06_cursors.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/06_cursors.sql) | **Exercise 6**: Explicit Cursors (`GenerateMonthlyStatements`, `ApplyAnnualFee`, `UpdateLoanInterestRates`). |
| [`07_packages.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/07_packages.sql) | **Exercise 7**: PL/SQL Packages (`CustomerManagement`, `EmployeeManagement`, `AccountOperations`). |

---

## 🚀 How to Run in VS Code

### Step 1: Open Folder in VS Code
1. Launch **Visual Studio Code**.
2. Click **File > Open Folder...** and select:
   `C:\Internapply\COGNIZANT\Codes\PLSQL`

### Step 2: Install Oracle VS Code Extension
1. Open Extensions (`Ctrl+Shift+X` or `Cmd+Shift+X`).
2. Search for **Oracle Developer Tools for VS Code (SQL and PL/SQL)** and click **Install**.

### Step 3: Connect to your Oracle DB
1. Click the **Oracle Database Explorer** icon on the left Activity Bar.
2. Click **+** to add a new connection.
3. Enter your Connection Details (Username, Password, Host, Port `1521`, Service Name / SID).

### Step 4: Execute Scripts
1. Open [`00_schema_and_data.sql`](file:///C:/Internapply/COGNIZANT/Codes/PLSQL/00_schema_and_data.sql) first to set up the tables and seed data.
2. Highlight any query or press `Ctrl+Enter` (or Right-Click > **Execute**) to run the script against your connected Oracle database.
3. Open any of the exercise files (`01` through `07`) and run them sequentially.
4. Output and `DBMS_OUTPUT.PUT_LINE` logs will be displayed in the **PL/SQL Output / Messages** window at the bottom of VS Code.
