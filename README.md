# ATM Simulation in Oracle PL/SQL

This project simulates ATM operations using Oracle Database (11g/12c/19c+).  
It includes login, balance inquiry, credit, debit, fund transfer, PIN management, and transaction history.

## Features
- Create PIN (new user)
- Change PIN
- Check Balance
- Deposit (Credit)
- Withdraw (Debit)
- Fund Transfer
- Last 5 Transactions
- Transaction History table for audit

## Prerequisites
- Oracle Database (11g/12c/19c+)
- SQL*Plus or SQL Developer
- DBMS_OUTPUT must be enabled to see messages

## Setup
1. Run `schema.sql` to create tables and insert demo data.
2. Run `procedures.sql` to create all stored procedures.
3. Run `simulation.sql` to create the ATM_SIMULATION master procedure.

## Example Usage
```sql
-- Start simulation for account 101 with PIN 1234
EXEC ATM_SIMULATION;

-- Run specific operations:
EXEC CHECK_BALANCE(101, 1234);
EXEC CREDIT_AMOUNT(101, 2000);
EXEC DEBIT_AMOUNT(101, 1234, 1500);
EXEC FUND_TRANSFER(101, 102, 1234, 1000);
EXEC LAST_FIVE_TXN(101);
```

## Notes
- PINs are stored in plain numeric format (for demo only). For real systems, use hashing.
- Includes simple error handling with DBMS_OUTPUT messages.
- Transaction history is automatically recorded.

---
