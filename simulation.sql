-- Master ATM Simulation procedure
CREATE OR REPLACE PROCEDURE ATM_SIMULATION IS
BEGIN
    DBMS_OUTPUT.PUT_LINE('=======================================');
    DBMS_OUTPUT.PUT_LINE('         ATM SIMULATION - START        ');
    DBMS_OUTPUT.PUT_LINE('=======================================');

    DBMS_OUTPUT.PUT_LINE('Select operation:');
    DBMS_OUTPUT.PUT_LINE('1. Check Balance ----  CHECK_BALANCE(account_number, PIN)');
    DBMS_OUTPUT.PUT_LINE('2. Credit ----  CREDIT_AMOUNT(account_number, Amount)');
    DBMS_OUTPUT.PUT_LINE('3. Withdraw ---- DEBIT_AMOUNT(account_number, PIN, Amount)');
    DBMS_OUTPUT.PUT_LINE('4. Fund Transfer ---- FUND_TRANSFER(from_acc, to_acc, PIN, Amount)');
    DBMS_OUTPUT.PUT_LINE('5. Create PIN ---- CREATE_PIN(account_number, new_pin)');
    DBMS_OUTPUT.PUT_LINE('6. Change PIN ---- CHANGE_PIN(account_number, old_pin, new_pin)');
    DBMS_OUTPUT.PUT_LINE('7. Last 5 Transactions ---- LAST_FIVE_TXN(account_number)');
END;
/
