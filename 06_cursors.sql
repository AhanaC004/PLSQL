-- =============================================================================
-- Exercise 6: Cursors
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: GenerateMonthlyStatements - Explicit cursor for monthly statements
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 6: Scenario 1 ---
DECLARE
    CURSOR c_monthly_statements IS
        SELECT c.CustomerID, c.Name AS CustomerName, a.AccountID, a.AccountType,
               t.TransactionID, t.TransactionDate, t.Amount, t.TransactionType
        FROM Customers c
        JOIN Accounts a ON c.CustomerID = a.CustomerID
        JOIN Transactions t ON a.AccountID = t.AccountID
        WHERE TRUNC(t.TransactionDate, 'MM') = TRUNC(SYSDATE, 'MM')
        ORDER BY c.CustomerID, t.TransactionDate;

    v_rec c_monthly_statements%ROWTYPE;
    v_current_customer NUMBER := -1;
BEGIN
    DBMS_OUTPUT.PUT_LINE('====================================================');
    DBMS_OUTPUT.PUT_LINE('               MONTHLY STATEMENTS                   ');
    DBMS_OUTPUT.PUT_LINE('====================================================');

    OPEN c_monthly_statements;
    LOOP
        FETCH c_monthly_statements INTO v_rec;
        EXIT WHEN c_monthly_statements%NOTFOUND;

        IF v_current_customer != v_rec.CustomerID THEN
            v_current_customer := v_rec.CustomerID;
            DBMS_OUTPUT.PUT_LINE('');
            DBMS_OUTPUT.PUT_LINE('Customer: ' || v_rec.CustomerName || ' (ID: ' || v_rec.CustomerID || ')');
            DBMS_OUTPUT.PUT_LINE('----------------------------------------------------');
        END IF;

        DBMS_OUTPUT.PUT_LINE('  Acc #' || v_rec.AccountID || ' [' || v_rec.AccountType || '] | Txn #' || 
                             v_rec.TransactionID || ' | ' || TO_CHAR(v_rec.TransactionDate, 'YYYY-MM-DD') || 
                             ' | ' || RPAD(v_rec.TransactionType, 10) || ' | $' || v_rec.Amount);
    END LOOP;
    CLOSE c_monthly_statements;
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 2: ApplyAnnualFee - Explicit cursor to deduct annual maintenance fee
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 6: Scenario 2 ---
DECLARE
    v_annual_fee CONSTANT NUMBER := 50; -- $50 maintenance fee
    CURSOR c_accounts IS
        SELECT AccountID, CustomerID, Balance
        FROM Accounts
        FOR UPDATE OF Balance;
        
    v_acc c_accounts%ROWTYPE;
BEGIN
    OPEN c_accounts;
    LOOP
        FETCH c_accounts INTO v_acc;
        EXIT WHEN c_accounts%NOTFOUND;

        UPDATE Accounts
        SET Balance = Balance - v_annual_fee,
            LastModified = SYSDATE
        WHERE CURRENT OF c_accounts;

        DBMS_OUTPUT.PUT_LINE('Deducted $' || v_annual_fee || ' annual fee from Account ID: ' || v_acc.AccountID || 
                             '. New Balance: $' || (v_acc.Balance - v_annual_fee));
    END LOOP;
    CLOSE c_accounts;
    COMMIT;
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 3: UpdateLoanInterestRates - Explicit cursor to update loan interest rates
-- Policy: Loans > $15,000 get 0.5% rate increase; others get 0.25% increase
-- -----------------------------------------------------------------------------
PROMPT --- Executing Exercise 6: Scenario 3 ---
DECLARE
    CURSOR c_loans IS
        SELECT LoanID, CustomerID, LoanAmount, InterestRate
        FROM Loans
        FOR UPDATE OF InterestRate;

    v_loan c_loans%ROWTYPE;
    v_new_rate NUMBER;
BEGIN
    OPEN c_loans;
    LOOP
        FETCH c_loans INTO v_loan;
        EXIT WHEN c_loans%NOTFOUND;

        IF v_loan.LoanAmount > 15000 THEN
            v_new_rate := v_loan.InterestRate + 0.50;
        ELSE
            v_new_rate := v_loan.InterestRate + 0.25;
        END IF;

        UPDATE Loans
        SET InterestRate = v_new_rate
        WHERE CURRENT OF c_loans;

        DBMS_OUTPUT.PUT_LINE('Loan #' || v_loan.LoanID || ' (Amount: $' || v_loan.LoanAmount || 
                             ') rate updated from ' || v_loan.InterestRate || '% to ' || v_new_rate || '%.');
    END LOOP;
    CLOSE c_loans;
    COMMIT;
END;
/
