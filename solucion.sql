#DAR DE BAJA A UN EMPLEADO

USE employees_db;
DELIMITER //

CREATE OR REPLACE PROCEDURE p_end_contract(p_employee_id INT, p_end_date DATE)
BEGIN
    DECLARE v_employee ROW TYPE OF employees;

    IF NOT EXISTS (SELECT 1 FROM employees WHERE employee_id = p_employee_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado no existe';
    END IF;

    SELECT * INTO v_employee
    FROM employees
    WHERE employee_id = p_employee_id;
    
    IF v_employee.end_date IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El empleado ya ha terminado su contrato';
    END IF;

    UPDATE employees
    SET end_date = p_end_date
    WHERE employee_id = p_employee_id;

    UPDATE employees
    SET boss_id = v_employee.boss_id
    WHERE boss_id = p_employee_id
      AND end_date IS NULL;
END //

DELIMITER ;

DELIMITER //
CREATE OR REPLACE FUNCTION f_num_subordinates(p_employee_id INT) RETURNS INT
BEGIN 
	DECLARE v_count INT;
	
	SELECT COUNT(*) INTO v_count
	FROM employees e
	WHERE e.boss_id=p_employee_id AND e.end_date IS NULL;
	
	RETURN v_count;
END //
DELIMITER ;

-- CALL p_populate();
-- 
-- SELECT f_num_subordinates(1);
-- CALL p_end_contract(1, '2026-12-31');
-- 
-- SELECT * FROM employees;
-- SELECT f_num_subordinates(1);
-- 
-- CALL p_end_contract(4, '2026-12-31');
-- CALL p_end_contract(99, '2026-12-31');

#Ejercicio 2 (Subir salarios)

DELIMITER //
CREATE OR REPLACE PROCEDURE p_raise_department_salaries(p_department_id INT, p_percentage DOUBLE)
BEGIN 
	IF NOT EXISTS(SELECT * FROM employees e WHERE e.department_id=p_department_id AND e.end_date IS NULL) THEN 
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No se pueden aumentar salarios de departamentos sin empleados'
	END IF;
	
	IF (p_percentage <=10 AND p_percentage >0) THEN 
		UPDATE employees e
		SET e.salary=e.salary + e.salary *(p_percentage/100)
		WHERE e.department_id=p_department_id AND e.end_date IS NULL;
	ELSE THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El porcentaje es erroneo';				
END //
DELIMITER ;		
		


