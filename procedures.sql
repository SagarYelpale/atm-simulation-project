
ATM Simulation - Step-by-step instructions and complete PL/SQL code
=================================================================

PURPOSE
-------
This text file contains a complete Oracle PL/SQL ATM simulation:
1) Login
2) Check Balance
3) Credit (Deposit)
4) Debit (Withdraw)
5) Fund Transfer
6) Create PIN (new user only)
7) Change PIN

Prerequisites
-------------
- Oracle Database (11g/12c/19c+)
- SQL*Plus or SQL Developer (DBMS_OUTPUT must be enabled to see messages)
- A user/schema with privileges to create tables and procedures

How to use
----------
1. Run the table creation scripts.
2. Insert demo data (optional).
3. Create the procedures.
4. Call the master procedure to start the ATM simulation:
   Example (SQL*Plus / SQL Developer):
     EXEC ATM_SIMULATION(101, 1234);
   SQL*Plus will prompt for substitution variables (e.g. &choice, &amt, &new_pin, &to_acc) used inside the procedure.

------------------------------
SQL / PL/SQL Scripts (copy & run)
------------------------------

-- 1. TABLES
------------------------------------------------
CREATE TABLE CUSTOMER (
    CUST_ID      NUMBER PRIMARY KEY,
    FULL_NAME    VARCHAR2(100),
    MOBILE_NO    VARCHAR2(15) UNIQUE,
    EMAIL_ID     VARCHAR2(100),
    CREATED_DATE DATE DEFAULT SYSDATE
);

CREATE TABLE ACCOUNT (
    ACC_ID       NUMBER PRIMARY KEY,
    CUST_ID      NUMBER REFERENCES CUSTOMER(CUST_ID),
    BALANCE      NUMBER(12,2) DEFAULT 0,
    ACC_TYPE     VARCHAR2(20)
);

CREATE TABLE ATM_PIN (
    ACC_ID NUMBER PRIMARY KEY REFERENCES ACCOUNT(ACC_ID),
    PIN    NUMBER(4)
);

CREATE TABLE TRANSACTION_HISTORY (
    TXN_ID      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ACC_ID      NUMBER REFERENCES ACCOUNT(ACC_ID),
    TXN_TYPE    VARCHAR2(30),  -- 'DEBIT', 'CREDIT', 'TRANSFER-IN', 'TRANSFER-OUT'
    AMOUNT      NUMBER(12,2),
    TXN_DATE    DATE DEFAULT SYSDATE
);

-- Optional: sample demo data
------------------------------------------------
INSERT INTO CUSTOMER (CUST_ID, FULL_NAME, MOBILE_NO, EMAIL_ID)
VALUES (1, 'SMITH', '9999999999', 'smith@example.com');

INSERT INTO CUSTOMER (CUST_ID, FULL_NAME, MOBILE_NO, EMAIL_ID)
VALUES (2, 'ALLEN', '88888888', 'allen@example.com');

INSERT INTO ACCOUNT (ACC_ID, CUST_ID, BALANCE, ACC_TYPE)
VALUES (101, 1, 5000, 'SAVINGS');

INSERT INTO ACCOUNT (ACC_ID, CUST_ID, BALANCE, ACC_TYPE)
VALUES (102, 2, 8000, 'SAVINGS');

-- If you want to pre-create PIN (for testing)
INSERT INTO ATM_PIN (ACC_ID, PIN) VALUES (101, 1234);
INSERT INTO ATM_PIN (ACC_ID, PIN) VALUES (102, 4567);



COMMIT;

-- 2. PROCEDURES: Create PIN (new user only)
------------------------------------------------
CREATE OR REPLACE PROCEDURE CREATE_PIN(p_acc_id NUMBER, p_pin NUMBER) IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM ATM_PIN WHERE ACC_ID = p_acc_id;

    IF v_count = 0 THEN
        INSERT INTO ATM_PIN (ACC_ID, PIN) VALUES (p_acc_id, p_pin);
        DBMS_OUTPUT.PUT_LINE('PIN created successfully for account ' || p_acc_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('PIN already exists for account ' || p_acc_id || '. Use Change PIN instead.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in CREATE_PIN: ' || SQLERRM);
END;
/
-- 3. PROCEDURE: Change PIN
------------------------------------------------
CREATE OR REPLACE PROCEDURE CHANGE_PIN(p_acc_id NUMBER, p_old_pin NUMBER, p_new_pin NUMBER) IS
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM ATM_PIN WHERE ACC_ID = p_acc_id AND PIN = p_old_pin;

    IF v_count = 1 THEN
        UPDATE ATM_PIN SET PIN = p_new_pin WHERE ACC_ID = p_acc_id;
        DBMS_OUTPUT.PUT_LINE('PIN changed successfully for account ' || p_acc_id);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Invalid old PIN or account.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in CHANGE_PIN: ' || SQLERRM);
END;
/
-- 4. PROCEDURE: Check Balance
------------------------------------------------
CREATE OR REPLACE PROCEDURE CHECK_BALANCE(p_acc_id NUMBER, p_pin NUMBER) IS
    v_balance NUMBER;
BEGIN
    SELECT a.BALANCE INTO v_balance
    FROM ACCOUNT a JOIN ATM_PIN p ON a.ACC_ID = p.ACC_ID
    WHERE a.ACC_ID = p_acc_id AND p.PIN = p_pin;

    DBMS_OUTPUT.PUT_LINE('Current Balance for account ' || p_acc_id || ' : ' || TO_CHAR(v_balance));
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid account or PIN.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in CHECK_BALANCE: ' || SQLERRM);
END;
/
-- 5. PROCEDURE: Credit (Deposit)
------------------------------------------------
CREATE OR REPLACE PROCEDURE CREDIT_AMOUNT(p_acc_id NUMBER, p_amt NUMBER) IS
BEGIN
    UPDATE ACCOUNT SET BALANCE = BALANCE + p_amt WHERE ACC_ID = p_acc_id;
    INSERT INTO TRANSACTION_HISTORY (ACC_ID, TXN_TYPE, AMOUNT) VALUES (p_acc_id, 'CREDIT', p_amt);
    DBMS_OUTPUT.PUT_LINE('Amount ' || p_amt || ' credited to account ' || p_acc_id);
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in CREDIT_AMOUNT: ' || SQLERRM);
END;
/
-- 6. PROCEDURE: Debit (Withdraw)
------------------------------------------------
CREATE OR REPLACE PROCEDURE DEBIT_AMOUNT(p_acc_id NUMBER, p_pin NUMBER, p_amt NUMBER) IS
    v_balance NUMBER;
BEGIN
    SELECT a.BALANCE INTO v_balance
    FROM ACCOUNT a JOIN ATM_PIN p ON a.ACC_ID = p.ACC_ID
    WHERE a.ACC_ID = p_acc_id AND p.PIN = p_pin;

    IF v_balance >= p_amt THEN
        UPDATE ACCOUNT SET BALANCE = BALANCE - p_amt WHERE ACC_ID = p_acc_id;
        INSERT INTO TRANSACTION_HISTORY (ACC_ID, TXN_TYPE, AMOUNT) VALUES (p_acc_id, 'DEBIT', p_amt);
        DBMS_OUTPUT.PUT_LINE('Withdrawal successful. Amount: ' || p_amt || '. Remaining Balance: ' || TO_CHAR(v_balance - p_amt));
    ELSE
        DBMS_OUTPUT.PUT_LINE('Insufficient balance. Current Balance: ' || TO_CHAR(v_balance));
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid account or PIN.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in DEBIT_AMOUNT: ' || SQLERRM);
END;
/
-- 7. PROCEDURE: Fund Transfer
------------------------------------------------
CREATE OR REPLACE PROCEDURE FUND_TRANSFER(p_from_acc NUMBER, p_to_acc NUMBER, p_pin NUMBER, p_amt NUMBER) IS
    v_balance NUMBER;
    v_to_exists NUMBER;
BEGIN
    -- Validate from account and pin & get balance
    SELECT a.BALANCE INTO v_balance
    FROM ACCOUNT a JOIN ATM_PIN p ON a.ACC_ID = p.ACC_ID
    WHERE a.ACC_ID = p_from_acc AND p.PIN = p_pin;

    -- Check destination account exists
    SELECT COUNT(*) INTO v_to_exists FROM ACCOUNT WHERE ACC_ID = p_to_acc;
    IF v_to_exists = 0 THEN
        DBMS_OUTPUT.PUT_LINE('Destination account ' || p_to_acc || ' does not exist.');
        RETURN;
    END IF;

    IF v_balance >= p_amt THEN
        UPDATE ACCOUNT SET BALANCE = BALANCE - p_amt WHERE ACC_ID = p_from_acc;
        UPDATE ACCOUNT SET BALANCE = BALANCE + p_amt WHERE ACC_ID = p_to_acc;

        INSERT INTO TRANSACTION_HISTORY (ACC_ID, TXN_TYPE, AMOUNT) VALUES (p_from_acc, 'TRANSFER-OUT', p_amt);
        INSERT INTO TRANSACTION_HISTORY (ACC_ID, TXN_TYPE, AMOUNT) VALUES (p_to_acc, 'TRANSFER-IN', p_amt);

        DBMS_OUTPUT.PUT_LINE('Fund Transfer successful. ' || p_amt || ' transferred from ' || p_from_acc || ' to ' || p_to_acc);
    ELSE
        DBMS_OUTPUT.PUT_LINE('Insufficient balance in account ' || p_from_acc || '. Current Balance: ' || TO_CHAR(v_balance));
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Invalid from-account or PIN.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in FUND_TRANSFER: ' || SQLERRM);
END;
/
-- 8. PROCEDURE: Last Five Transactions (utility)
------------------------------------------------
CREATE OR REPLACE PROCEDURE LAST_FIVE_TXN(p_acc_id NUMBER) IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('  Last 5 Transactions for account ' || p_acc_id);
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(RPAD('DATE', 22) || RPAD('TYPE', 15) || LPAD('AMOUNT', 10));
    DBMS_OUTPUT.PUT_LINE('-----------------------------------------------');

    FOR rec IN (
        SELECT TXN_TYPE,
               AMOUNT,
               TXN_DATE
        FROM TRANSACTION_HISTORY
        WHERE ACC_ID = p_acc_id
        ORDER BY TXN_DATE DESC
        FETCH FIRST 5 ROWS ONLY
    ) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(TO_CHAR(rec.TXN_DATE, 'DD-MON-YYYY HH24:MI:SS'), 22) ||
            RPAD(rec.TXN_TYPE, 15) ||
            LPAD(rec.AMOUNT, 10)
        );
    END LOOP;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in LAST_FIVE_TXN: ' || SQLERRM);
END;
/

-- 9. MASTER PROCEDURE: ATM_SIMULATION (login + loop menu)
------------------------------------------------
create or replace PROCEDURE ATM_SIMULATION
 IS

BEGIN
    DBMS_OUTPUT.PUT_LINE('=======================================');
    DBMS_OUTPUT.PUT_LINE('         ATM SIMULATION - START        ');
    DBMS_OUTPUT.PUT_LINE('=======================================');

    -- 2) SHOW MENU
    DBMS_OUTPUT.PUT_LINE('Select below option and call the procedure option:');
    DBMS_OUTPUT.PUT_LINE('1.Check Balance ----  CHECK_BALANCE(account_number, PIN number)');

    DBMS_OUTPUT.PUT_LINE('2. Credit-- CREDIT_AMOUNT(account_number, Amount)');

    DBMS_OUTPUT.PUT_LINE('3. Withdraw -- DEBIT_AMOUNT(account_number, PIN number, Amount)');

    DBMS_OUTPUT.PUT_LINE('4. Fund Transfer -- FUND_TRANSFER(From account,TO account, pin number, Amount) ');
    DBMS_OUTPUT.PUT_LINE('5. Create PIN  --   CREATE_PIN(account_number, new pin);');
    DBMS_OUTPUT.PUT_LINE('6. Change PIN --  CHANGE_PIN(account_number, old pin number, new pin number)');
    DBMS_OUTPUT.PUT_LINE('7. Last 5 Transactions -- LAST_FIVE_TXN(account_number) ');

EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error in ATM_SIMULATION: ' || SQLERRM);
END;
/

-- 10. USAGE NOTES
------------------------------------------------
- SQL*Plus substitution variables (&choice, &amt, &to_acc, &new_pin) are prompted when you run the procedure.
  Example flow:
    EXEC ss
    Enter value for choice: 1
    -- Shows balance; then menu repeats

- CREATE_PIN is intended for accounts without a PIN. If you attempt to create a pin for an account that already has a PIN, the procedure will inform you and suggest using CHANGE_PIN.

- CHANGE_PIN modifies the PIN in the database, but since the master procedure receives p_pin as an IN parameter at start,
  you must re-run ATM_SIMULATION with the new PIN to continue a session under the new PIN.

- For a production-grade simulator, consider:
  * Using packages
  * Enhancing security (PIN hashing, lockout after N attempts)
  * Transaction management with SAVEPOINTS/ROLLBACK for multi-step operations
  * A front-end/UI rather than using substitution variables

-- END OF SCRIPT
------------------------------------------------
