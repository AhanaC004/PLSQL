-- =============================================================================
-- Exercise 2: Error Handling
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: SafeTransferFunds - Handles exception during fund transfer
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE SafeTransferFunds (
    p_from_account NUMBER,
    p_to_account   NUMBER,
    p_amount       NUMBER
) IS
    v_from_balance NUMBER;
    e_insufficient_funds EXCEPTION;
    e_invalid_account    EXCEPTION;
BEGIN
    IF p_amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Transfer amount must be greater than zero.');
    END IF;

    -- Check if source account exists and fetch balance
    BEGIN
        SELECT Balance INTO v_from_balance
        FROM Accounts
        WHERE AccountID = p_from_account
        FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_invalid_account;
    END;

    -- Verify sufficient funds
    IF v_from_balance < p_amount THEN
        RAISE e_insufficient_funds;
    END IF;

    -- Verify target account exists
    DECLARE
        v_dummy NUMBER;
    BEGIN
        SELECT 1 INTO v_dummy FROM Accounts WHERE AccountID = p_to_account FOR UPDATE;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE e_invalid_account;
    END;

    -- Perform Transfer
    UPDATE Accounts SET Balance = Balance - p_amount WHERE AccountID = p_from_account;
    UPDATE Accounts SET Balance = Balance + p_amount WHERE AccountID = p_to_account;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Successfully transferred $' || p_amount || ' from Account ' || p_from_account || ' to Account ' || p_to_account);

EXCEPTION
    WHEN e_insufficient_funds THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [SafeTransferFunds]: Insufficient balance in Account ' || p_from_account || '. Transaction rolled back.');
    WHEN e_invalid_account THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [SafeTransferFunds]: Invalid Account ID specified. Transaction rolled back.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [SafeTransferFunds]: ' || SQLERRM || '. Transaction rolled back.');
END SafeTransferFunds;
/

-- Test Scenario 1
PROMPT --- Testing SafeTransferFunds (Insufficient Funds Test) ---
EXEC SafeTransferFunds(1, 2, 50000);

-- -----------------------------------------------------------------------------
-- Scenario 2: UpdateSalary - Handles non-existing employee ID exception
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE UpdateSalary (
    p_emp_id     NUMBER,
    p_percentage NUMBER
) IS
    e_emp_not_found EXCEPTION;
BEGIN
    UPDATE Employees
    SET Salary = Salary + (Salary * (p_percentage / 100))
    WHERE EmployeeID = p_emp_id;

    IF SQL%NOTFOUND THEN
        RAISE e_emp_not_found;
    END IF;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Successfully updated salary for Employee ID: ' || p_emp_id);

EXCEPTION
    WHEN e_emp_not_found THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [UpdateSalary]: Employee ID ' || p_emp_id || ' does not exist.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [UpdateSalary]: ' || SQLERRM);
END UpdateSalary;
/

-- Test Scenario 2
PROMPT --- Testing UpdateSalary (Non-existing Employee Test) ---
EXEC UpdateSalary(999, 10);

-- -----------------------------------------------------------------------------
-- Scenario 3: AddNewCustomer - Handles duplicate customer ID exception
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE AddNewCustomer (
    p_cust_id NUMBER,
    p_name    VARCHAR2,
    p_dob     DATE,
    p_balance NUMBER
) IS
BEGIN
    INSERT INTO Customers (CustomerID, Name, DOB, Balance, LastModified)
    VALUES (p_cust_id, p_name, p_dob, p_balance, SYSDATE);

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Successfully added new customer ID: ' || p_cust_id);

EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [AddNewCustomer]: Customer with ID ' || p_cust_id || ' already exists. Insertion prevented.');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [AddNewCustomer]: ' || SQLERRM);
END AddNewCustomer;
/

-- Test Scenario 3
PROMPT --- Testing AddNewCustomer (Duplicate ID Test) ---
EXEC AddNewCustomer(1, 'John Duplicate', TO_DATE('1990-01-01', 'YYYY-MM-DD'), 500);
/
