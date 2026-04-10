DELIMITER //

CREATE PROCEDURE AddEmployee (
    IN emp_name VARCHAR(100),
    IN emp_salary DECIMAL(10,2),
    IN emp_dept VARCHAR(50)
)
BEGIN
    INSERT INTO employees(name, salary, department)
    VALUES (emp_name, emp_salary, emp_dept);
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE GetEmployeeCount (
    OUT total_count INT
)
BEGIN
    SELECT COUNT(*) INTO total_count FROM employees;
END //

DELIMITER ;

CALL GetEmployeeCount(@count);
SELECT @count;

DELIMITER //

CREATE PROCEDURE LogEmployeeChange (
    IN emp_id INT,
    IN action_type VARCHAR(50)
)
BEGIN
    INSERT INTO employee_audit(emp_id, action, change_time)
    VALUES (emp_id, action_type, NOW());
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER before_employee_insert
BEFORE INSERT ON employees
FOR EACH ROW
BEGIN
    IF NEW.salary <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Salary must be greater than 0';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER after_order_insert
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE id = NEW.product_id;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER after_employee_update
AFTER UPDATE ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employee_log(emp_id, old_salary, new_salary, change_time)
    VALUES (OLD.id, OLD.salary, NEW.salary, NOW());
END //

DELIMITER ;
DROP TRIGGER IF EXISTS after_employee_update;