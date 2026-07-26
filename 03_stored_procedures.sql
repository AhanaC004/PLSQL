-- =============================================================================
-- Exercise 3: Stored Procedures
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: ProcessMonthlyInterest - Applies 1% interest to all savings accounts
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE ProcessMonthlyInterest IS
    v_updated_count NUMBER := 0;
BEGIN
    UPDATE Accounts
    SET Balance = Balance * 1.01,
        LastModified = SYSDATE
    WHERE AccountType = 'Savings';
    
    v_updated_count := SQL%ROWCOUNT;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('ProcessMonthlyInterest completed. Processed 1% interest for ' || v_updated_count || ' Savings account(s).');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [ProcessMonthlyInterest]: ' || SQLERRM);
END ProcessMonthlyInterest;
/

-- Test Scenario 1
PROMPT --- Testing ProcessMonthlyInterest ---
EXEC ProcessMonthlyInterest;

-- -----------------------------------------------------------------------------
-- Scenario 2: UpdateEmployeeBonus - Adds a bonus percentage to employees in department
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE UpdateEmployeeBonus (
    p_department  VARCHAR2,
    p_bonus_pct   NUMBER
) IS
    v_updated_count NUMBER := 0;
BEGIN
    UPDATE Employees
    SET Salary = Salary + (Salary * (p_bonus_pct / 100))
    WHERE UPPER(Department) = UPPER(p_department);
    
    v_updated_count := SQL%ROWCOUNT;
    COMMIT;
    
    DBMS_OUTPUT.PUT_LINE('UpdateEmployeeBonus completed. Applied ' || p_bonus_pct || '% bonus to ' || v_updated_count || ' employee(s) in ' || p_department || ' department.');
EXCEPTION
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [UpdateEmployeeBonus]: ' || SQLERRM);
END UpdateEmployeeBonus;
/

-- Test Scenario 2
PROMPT --- Testing UpdateEmployeeBonus ---
EXEC UpdateEmployeeBonus('IT', 5);

-- -----------------------------------------------------------------------------
-- Scenario 3: TransferFunds - Standard fund transfer procedure with balance check
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PROCEDURE TransferFunds (
    p_from_acc NUMBER,
    p_to_acc   NUMBER,
    p_amount   NUMBER
) IS
    v_source_balance NUMBER;
BEGIN
    IF p_amount <= 0 THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [TransferFunds]: Transfer amount must be positive.');
        RETURN;
    END IF;

    -- Retrieve source account balance
    SELECT Balance INTO v_source_balance
    FROM Accounts
    WHERE AccountID = p_from_acc;

    -- Verify sufficient funds
    IF v_source_balance < p_amount THEN
        DBMS_OUTPUT.PUT_LINE('ERROR [TransferFunds]: Insufficient balance in source Account ID ' || p_from_acc || '. Available: $' || v_source_balance);
        RETURN;
    END IF;

    -- Debit from source and credit to target
    UPDATE Accounts SET Balance = Balance - p_amount, LastModified = SYSDATE WHERE AccountID = p_from_acc;
    UPDATE Accounts SET Balance = Balance + p_amount, LastModified = SYSDATE WHERE AccountID = p_to_acc;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Transfer successful: $' || p_amount || ' transferred from Account ' || p_from_acc || ' to Account ' || p_to_acc || '.');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [TransferFunds]: One or both account IDs do not exist.');
    WHEN OTHERS THEN
        ROLLBACK;
        DBMS_OUTPUT.PUT_LINE('ERROR [TransferFunds]: ' || SQLERRM);
END TransferFunds;
/

-- Test Scenario 3
PROMPT --- Testing TransferFunds ---
EXEC TransferFunds(1, 2, 200);
/
