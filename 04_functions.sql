-- =============================================================================
-- Exercise 4: Functions
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: CalculateAge - Returns age in years given DOB
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION CalculateAge (
    p_dob DATE
) RETURN NUMBER IS
    v_age NUMBER;
BEGIN
    IF p_dob IS NULL THEN
        RETURN NULL;
    END IF;
    
    v_age := TRUNC(MONTHS_BETWEEN(SYSDATE, p_dob) / 12);
    RETURN v_age;
END CalculateAge;
/

-- Test Scenario 1
PROMPT --- Testing CalculateAge ---
DECLARE
    v_test_age NUMBER;
BEGIN
    v_test_age := CalculateAge(TO_DATE('1990-05-15', 'YYYY-MM-DD'));
    DBMS_OUTPUT.PUT_LINE('Calculated Age: ' || v_test_age || ' years.');
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 2: CalculateMonthlyInstallment - Computes loan EMI
-- Formula: EMI = [P x r x (1+r)^n] / [(1+r)^n – 1]
-- P = Loan Amount, r = Monthly Interest Rate (Annual Rate / 12 / 100), n = Total Months (Years * 12)
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION CalculateMonthlyInstallment (
    p_loan_amount   NUMBER,
    p_annual_rate   NUMBER,
    p_years         NUMBER
) RETURN NUMBER IS
    v_monthly_rate NUMBER;
    v_total_months NUMBER;
    v_installment  NUMBER;
BEGIN
    IF p_loan_amount <= 0 OR p_years <= 0 THEN
        RETURN 0;
    END IF;

    -- If interest rate is 0, simple division
    IF p_annual_rate = 0 THEN
        RETURN ROUND(p_loan_amount / (p_years * 12), 2);
    END IF;

    v_monthly_rate := (p_annual_rate / 100) / 12;
    v_total_months := p_years * 12;

    v_installment := (p_loan_amount * v_monthly_rate * POWER(1 + v_monthly_rate, v_total_months)) /
                     (POWER(1 + v_monthly_rate, v_total_months) - 1);

    RETURN ROUND(v_installment, 2);
END CalculateMonthlyInstallment;
/

-- Test Scenario 2
PROMPT --- Testing CalculateMonthlyInstallment ---
DECLARE
    v_emi NUMBER;
BEGIN
    -- $10,000 loan at 7.5% per annum for 5 years
    v_emi := CalculateMonthlyInstallment(10000, 7.5, 5);
    DBMS_OUTPUT.PUT_LINE('Monthly Installment for $10,000 at 7.5% for 5 years: $' || v_emi);
END;
/

-- -----------------------------------------------------------------------------
-- Scenario 3: HasSufficientBalance - Returns BOOLEAN if account has >= amount
-- -----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION HasSufficientBalance (
    p_account_id NUMBER,
    p_amount     NUMBER
) RETURN BOOLEAN IS
    v_balance NUMBER;
BEGIN
    SELECT Balance INTO v_balance
    FROM Accounts
    WHERE AccountID = p_account_id;

    IF v_balance >= p_amount THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN FALSE;
    WHEN OTHERS THEN
        RETURN FALSE;
END HasSufficientBalance;
/

-- Test Scenario 3
PROMPT --- Testing HasSufficientBalance ---
DECLARE
    v_has_funds BOOLEAN;
BEGIN
    v_has_funds := HasSufficientBalance(1, 500);
    IF v_has_funds THEN
        DBMS_OUTPUT.PUT_LINE('Account 1 HAS sufficient balance for $500.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('Account 1 DOES NOT have sufficient balance for $500.');
    END IF;
END;
/
