-- =============================================================================
-- Exercise 1: Control Structures
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: Apply 1% discount to loan interest rates for customers above 60 years old.
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 1: Scenario 1 ---
DECLARE
    v_age NUMBER;
BEGIN
    FOR c IN (SELECT CustomerID, Name, DOB FROM Customers) LOOP
        -- Calculate age in years
        v_age := TRUNC(MONTHS_BETWEEN(SYSDATE, c.DOB) / 12);
        
        IF v_age > 60 THEN
            UPDATE Loans
            SET InterestRate = InterestRate - 1.0
            WHERE CustomerID = c.CustomerID;
            
            DBMS_OUTPUT.PUT_LINE('Applied 1% interest discount for Customer: ' || c.Name || ' (Age: ' || v_age || ')');
        END IF;
    END LOOP;
    COMMIT;
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 2: Promote customer to VIP status (IsVIP = 'TRUE') if balance > $10,000.
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 1: Scenario 2 ---
BEGIN
    FOR c IN (SELECT CustomerID, Name, Balance FROM Customers) LOOP
        IF c.Balance > 10000 THEN
            UPDATE Customers
            SET IsVIP = 'TRUE'
            WHERE CustomerID = c.CustomerID;
            
            DBMS_OUTPUT.PUT_LINE('Customer ' || c.Name || ' (Balance: $' || c.Balance || ') promoted to VIP.');
        ELSE
            UPDATE Customers
            SET IsVIP = 'FALSE'
            WHERE CustomerID = c.CustomerID;
        END IF;
    END LOOP;
    COMMIT;
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 3: Fetch loans due in the next 30 days and print reminder messages.
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 1: Scenario 3 ---
DECLARE
    CURSOR c_due_loans IS
        SELECT l.LoanID, l.LoanAmount, l.EndDate, c.Name, c.CustomerID
        FROM Loans l
        JOIN Customers c ON l.CustomerID = c.CustomerID
        WHERE l.EndDate BETWEEN SYSDATE AND SYSDATE + 30;
BEGIN
    FOR r IN c_due_loans LOOP
        DBMS_OUTPUT.PUT_LINE('REMINDER: Dear ' || r.Name || ' (Customer ID: ' || r.CustomerID || 
                             '), your loan #' || r.LoanID || ' of $' || r.LoanAmount || 
                             ' is due on ' || TO_CHAR(r.EndDate, 'YYYY-MM-DD') || '.');
    END LOOP;
END;
/
