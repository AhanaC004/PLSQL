-- =============================================================================
-- Exercise 7: Packages
-- =============================================================================

SET SERVEROUTPUT ON;

-- -----------------------------------------------------------------------------
-- Scenario 1: CustomerManagement Package
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE CustomerManagement AS
    PROCEDURE AddCustomer(p_id NUMBER, p_name VARCHAR2, p_dob DATE, p_balance NUMBER);
    PROCEDURE UpdateCustomer(p_id NUMBER, p_name VARCHAR2, p_balance NUMBER);
    FUNCTION GetCustomerBalance(p_id NUMBER) RETURN NUMBER;
END CustomerManagement;
/

CREATE OR REPLACE PACKAGE BODY CustomerManagement AS
    PROCEDURE AddCustomer(p_id NUMBER, p_name VARCHAR2, p_dob DATE, p_balance NUMBER) IS
    BEGIN
        INSERT INTO Customers (CustomerID, Name, DOB, Balance, LastModified)
        VALUES (p_id, p_name, p_dob, p_balance, SYSDATE);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[CustomerManagement]: Added customer ID ' || p_id);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('[CustomerManagement ERROR]: Customer ID ' || p_id || ' already exists.');
    END AddCustomer;

    PROCEDURE UpdateCustomer(p_id NUMBER, p_name VARCHAR2, p_balance NUMBER) IS
    BEGIN
        UPDATE Customers
        SET Name = p_name, Balance = p_balance, LastModified = SYSDATE
        WHERE CustomerID = p_id;
        
        IF SQL%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('[CustomerManagement ERROR]: Customer ID ' || p_id || ' not found.');
        ELSE
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('[CustomerManagement]: Updated customer ID ' || p_id);
        END IF;
    END UpdateCustomer;

    FUNCTION GetCustomerBalance(p_id NUMBER) RETURN NUMBER IS
        v_balance NUMBER;
    BEGIN
        SELECT Balance INTO v_balance FROM Customers WHERE CustomerID = p_id;
        RETURN v_balance;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;
    END GetCustomerBalance;
END CustomerManagement;
/

-- Test Scenario 1
PROMPT --- Testing CustomerManagement Package ---
EXEC CustomerManagement.AddCustomer(10, 'Alice Wonderland', TO_DATE('1995-03-30', 'YYYY-MM-DD'), 3000);
SELECT CustomerManagement.GetCustomerBalance(10) AS Customer_10_Balance FROM DUAL;

-- -----------------------------------------------------------------------------
-- Scenario 2: EmployeeManagement Package
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE EmployeeManagement AS
    PROCEDURE HireEmployee(p_id NUMBER, p_name VARCHAR2, p_pos VARCHAR2, p_salary NUMBER, p_dept VARCHAR2, p_hire_date DATE);
    PROCEDURE UpdateEmployeeDetails(p_id NUMBER, p_pos VARCHAR2, p_salary NUMBER, p_dept VARCHAR2);
    FUNCTION CalculateAnnualSalary(p_id NUMBER) RETURN NUMBER;
END EmployeeManagement;
/

CREATE OR REPLACE PACKAGE BODY EmployeeManagement AS
    PROCEDURE HireEmployee(p_id NUMBER, p_name VARCHAR2, p_pos VARCHAR2, p_salary NUMBER, p_dept VARCHAR2, p_hire_date DATE) IS
    BEGIN
        INSERT INTO Employees (EmployeeID, Name, Position, Salary, Department, HireDate)
        VALUES (p_id, p_name, p_pos, p_salary, p_dept, p_hire_date);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[EmployeeManagement]: Hired employee ' || p_name || ' (ID: ' || p_id || ')');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('[EmployeeManagement ERROR]: Employee ID ' || p_id || ' already exists.');
    END HireEmployee;

    PROCEDURE UpdateEmployeeDetails(p_id NUMBER, p_pos VARCHAR2, p_salary NUMBER, p_dept VARCHAR2) IS
    BEGIN
        UPDATE Employees
        SET Position = p_pos, Salary = p_salary, Department = p_dept
        WHERE EmployeeID = p_id;
        
        IF SQL%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('[EmployeeManagement ERROR]: Employee ID ' || p_id || ' not found.');
        ELSE
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('[EmployeeManagement]: Updated details for employee ID ' || p_id);
        END IF;
    END UpdateEmployeeDetails;

    FUNCTION CalculateAnnualSalary(p_id NUMBER) RETURN NUMBER IS
        v_monthly_salary NUMBER;
    BEGIN
        SELECT Salary INTO v_monthly_salary FROM Employees WHERE EmployeeID = p_id;
        RETURN v_monthly_salary * 12;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN 0;
    END CalculateAnnualSalary;
END EmployeeManagement;
/

-- Test Scenario 2
PROMPT --- Testing EmployeeManagement Package ---
EXEC EmployeeManagement.HireEmployee(101, 'Charlie Tech', 'Engineer', 7500, 'IT', SYSDATE);
SELECT EmployeeManagement.CalculateAnnualSalary(101) AS Annual_Salary FROM DUAL;

-- -----------------------------------------------------------------------------
-- Scenario 3: AccountOperations Package
-- -----------------------------------------------------------------------------
CREATE OR REPLACE PACKAGE AccountOperations AS
    PROCEDURE OpenAccount(p_acc_id NUMBER, p_cust_id NUMBER, p_type VARCHAR2, p_init_balance NUMBER);
    PROCEDURE CloseAccount(p_acc_id NUMBER);
    FUNCTION GetTotalCustomerBalance(p_cust_id NUMBER) RETURN NUMBER;
END AccountOperations;
/

CREATE OR REPLACE PACKAGE BODY AccountOperations AS
    PROCEDURE OpenAccount(p_acc_id NUMBER, p_cust_id NUMBER, p_type VARCHAR2, p_init_balance NUMBER) IS
    BEGIN
        INSERT INTO Accounts (AccountID, CustomerID, AccountType, Balance, LastModified)
        VALUES (p_acc_id, p_cust_id, p_type, p_init_balance, SYSDATE);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('[AccountOperations]: Opened account #' || p_acc_id || ' for customer #' || p_cust_id);
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE('[AccountOperations ERROR]: Account ID ' || p_acc_id || ' already exists.');
    END OpenAccount;

    PROCEDURE CloseAccount(p_acc_id NUMBER) IS
    BEGIN
        DELETE FROM Accounts WHERE AccountID = p_acc_id;
        IF SQL%NOTFOUND THEN
            DBMS_OUTPUT.PUT_LINE('[AccountOperations ERROR]: Account ID ' || p_acc_id || ' not found.');
        ELSE
            COMMIT;
            DBMS_OUTPUT.PUT_LINE('[AccountOperations]: Closed account #' || p_acc_id);
        END IF;
    END CloseAccount;

    FUNCTION GetTotalCustomerBalance(p_cust_id NUMBER) RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT NVL(SUM(Balance), 0) INTO v_total
        FROM Accounts
        WHERE CustomerID = p_cust_id;
        
        RETURN v_total;
    END GetTotalCustomerBalance;
END AccountOperations;
/

-- Test Scenario 3
PROMPT --- Testing AccountOperations Package ---
EXEC AccountOperations.OpenAccount(1001, 1, 'Savings', 5000);
SELECT AccountOperations.GetTotalCustomerBalance(1) AS Total_Balance_Customer_1 FROM DUAL;
/
