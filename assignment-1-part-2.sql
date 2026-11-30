#Drop the 'employee' database if it exists and recreate it using the
#provided schema, ensuring that all tables are created with the
#appropriate constraints as instructed.

CREATE DATABASE employee;
USE employee;
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100)
);
CREATE TABLE location (
    location_id INT PRIMARY KEY,
    location VARCHAR(30)
);
CREATE TABLE employees (
    employee_id INT,
    employee_name VARCHAR(50),
    gender ENUM('M', 'F'),
    age INT,
    designation VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id)
        REFERENCES departments (department_id),
    location_id INT,
    FOREIGN KEY (location_id)
        REFERENCES location (location_id),
    salary NUMERIC(7 , 2 )
);

# Ensure that the "department_id" uniquely identifies each department.
ALTER TABLE departments ADD CONSTRAINT UNIQUE(department_id);

# Set up constraints on the "department_name" to avoid duplicate and null entries.
ALTER TABLE departments ADD CONSTRAINT UNIQUE(department_name);
ALTER TABLE departments MODIFY department_name VARCHAR(100) NOT NULL;

# Create a restriction to ensure that the employee's name is always provided.
ALTER TABLE employees MODIFY employee_name VARCHAR(50) NOT NULL;
# Enforce a condition to ensure that the employee's age is 18 or above.
ALTER TABLE employees ADD CHECK (age>=18);
# Automatically assign the current date to the "hire_date" field if notspecified.
ALTER TABLE employees ADD COLUMN hire_date DATE;
ALTER TABLE employees ALTER COLUMN hire_date SET DEFAULT (CURRENT_DATE());
#Automatically increment location ID:
ALTER TABLE location
MODIFY location_id INT AUTO_INCREMENT;

SELECT CONSTRAINT_NAME, COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'employee'
AND TABLE_NAME = 'employees'
AND REFERENCED_TABLE_NAME = 'location';

ALTER TABLE employees
DROP FOREIGN KEY employees_ibfk_2;

ALTER TABLE employees
ADD FOREIGN KEY (location_id)
REFERENCES location(location_id);
# Guarantee a distinct employee ID
ALTER TABLE employees
ADD PRIMARY KEY (employee_id);

