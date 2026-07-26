-- =============================================================================
-- Exercise 5: Triggers
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: UpdateCustomerLastModified - Automatically sets LastModified to SYSDATE
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER UpdateCustomerLastModified
BEFORE UPDATE ON Customers
FOR EACH ROW
BEGIN
    :NEW.LastModified := SYSDATE;
END;
/

-- Test Scenario 1
PROMPT --- Testing UpdateCustomerLastModified ---
UPDATE Customers SET Name = 'John Doe Updated' WHERE CustomerID = 1;
COMMIT;
/

-- -----------------------------------------------------------------------------
-- Scenario 2: LogTransaction - Inserts record into AuditLog when Transaction created
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER LogTransaction
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    INSERT INTO AuditLog (TransactionID, AccountID, Action, LogDate)
    VALUES (
        :NEW.TransactionID, 
        :NEW.AccountID, 
        'INSERTED: ' || :NEW.TransactionType || ' of $' || :NEW.Amount, 
        SYSDATE
    );
END;
/

-- Test Scenario 2
PROMPT --- Testing LogTransaction ---
INSERT INTO Transactions (TransactionID, AccountID, TransactionDate, Amount, TransactionType)
VALUES (101, 1, SYSDATE, 150, 'Deposit');
COMMIT;

SELECT * FROM AuditLog WHERE TransactionID = 101;

-- -----------------------------------------------------------------------------
-- Scenario 3: CheckTransactionRules - Validates deposit and withdrawal rules
-- -----------------------------------------------------------------------------
CREATE OR REPLACE TRIGGER CheckTransactionRules
BEFORE INSERT ON Transactions
FOR EACH ROW
DECLARE
    v_acc_balance NUMBER;
BEGIN
    -- Rule 1: Deposits must be strictly positive
    IF :NEW.TransactionType = 'Deposit' AND :NEW.Amount <= 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Deposit amount must be greater than zero.');
    END IF;

    -- Rule 2: Withdrawals cannot exceed account balance
    IF :NEW.TransactionType = 'Withdrawal' THEN
        IF :NEW.Amount <= 0 THEN
            RAISE_APPLICATION_ERROR(-20003, 'Withdrawal amount must be greater than zero.');
        END IF;

        SELECT Balance INTO v_acc_balance
        FROM Accounts
        WHERE AccountID = :NEW.AccountID;

        IF :NEW.Amount > v_acc_balance THEN
            RAISE_APPLICATION_ERROR(-20004, 'Withdrawal amount ($' || :NEW.Amount || 
                                           ') exceeds current balance ($' || v_acc_balance || ').');
        END IF;
    END IF;
END;
/

-- Test Scenario 3
PROMPT --- Testing CheckTransactionRules (Excess Withdrawal Test) ---
BEGIN
    INSERT INTO Transactions (TransactionID, AccountID, TransactionDate, Amount, TransactionType)
    VALUES (102, 2, SYSDATE, 999999, 'Withdrawal');
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Caught Trigger Rule Violation: ' || SQLERRM);
END;
/
