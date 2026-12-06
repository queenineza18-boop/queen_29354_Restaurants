# Phase V – PL/SQL Development

**Project Title:** Restaurant Order and Sales Tracking System (ROSTS)  
**Student Name:** Queen Ineza  
**Student ID:** 29354  
**Course:** INSY 8311 – Database Development with PL/SQL  
**Database:** Oracle Database 21c XE  
**Group:** [Insert your group]

## 1. Project Overview

The Restaurant Order and Sales Tracking System (ROSTS) uses Oracle PL/SQL to automate restaurant operations, including order creation, order line management, payment recording, order total calculation, and sales analysis.

The purpose of Phase V is to implement database programming objects that improve data accuracy, business rule enforcement, transaction management, and reporting.

## 2. PL/SQL Objects

This phase will include:

- **Procedures:** Four procedures for creating orders, adding order items, recording payments, and updating order status.
- **Functions:** Four functions for calculating order totals, retrieving order totals, validating menu items, and calculating tax.
- **Package:** One package grouping related restaurant operations and keeping helper routines private.
- **Explicit Cursor:** One cursor using BULK COLLECT and FORALL to process multiple records.
- **Window Functions:** Four analytical queries for ranking, previous/next values, and running totals.
- **Exception Handling:** Predefined and user-defined exceptions with clear error messages.

## 3. Design Questions

### 1. What business problem does each procedure or function solve, and why does the logic belong in the database?

Procedures will handle order creation, adding order items, recording payments, and updating order status. Functions will handle calculations, lookups, and validation.

Keeping these operations in the database helps enforce business rules consistently and reduces repeated logic across applications.

### 2. How will the code survive changes to column data types or sizes?

The implementation will use `%TYPE` and `%ROWTYPE` wherever appropriate. These declarations allow variables to follow the definitions of database columns and rows.

### 3. Which values might change, and how will hardcoding be avoided?

Values such as tax rates, payment methods, order statuses, and business rules may change. These values should be stored in database tables or configuration settings where appropriate instead of being repeated throughout the code.

### 4. What Oracle errors can each subprogram raise, and how will users receive understandable messages?

The subprograms will handle errors such as `NO_DATA_FOUND`, `DUP_VAL_ON_INDEX`, and `VALUE_ERROR`. User-defined exceptions and `RAISE_APPLICATION_ERROR` will provide clear messages for invalid business operations.

### 5. Where will COMMIT happen, inside a procedure or in the caller, and why?

Transaction control will generally remain with the calling program. This allows the caller to decide whether to commit or roll back a complete business operation. SAVEPOINT and ROLLBACK will be used in transaction tests.

### 6. What do the window function results tell about the business, and what decisions can they support?

Ranking functions can identify high-value menu items or orders. LAG and LEAD can compare previous and next records. Running totals can show how sales accumulate over time. These results can support business reporting and decision-making.

### 7. How will you prove every database object compiled without errors?

Compilation will be verified using Oracle's `USER_OBJECTS` and `USER_ERRORS` views. Screenshots will show the compilation status and database service information.

### 8. What naming convention will be used, and why?

The project will use consistent prefixes:

- `PR_` for procedures.
- `FN_` for functions.
- `PKG_` for packages.
- `CUR_` for cursors.
- `EX_` for user-defined exceptions.
- `p_` for parameters.
- `v_` for local variables.
- `c_` for constants.

This convention makes database objects easier to identify, understand, and maintain.

## 4. Testing Strategy

The project will test:

1. Normal inputs and successful operations.
2. Edge cases such as empty orders and zero quantities.
3. Invalid inputs and expected error messages.
4. Transaction rollback to confirm that failed operations do not leave unwanted changes.
5. Compilation status of all PL/SQL objects.

Expected and actual results will be recorded in the test documentation.

## 5. Project Folder Structure

```text
plsql/
│
├── README.md
├── procedures/
├── functions/
├── packages/
├── analytics/
└── tests/
```

The scripts will be numbered according to their execution order. Screenshots and test evidence will be stored in the project's screenshots directory.

## 6. Expected Outcome

At the end of Phase V, the system will contain tested PL/SQL procedures, functions, a package, cursor-based processing, analytical queries, and transaction handling to support restaurant order and sales management.
