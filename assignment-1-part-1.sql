CREATE DATABASE employee;
USE employee;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY
)on table
CREATE TABLE location (
    location_id INT PRIMARY KEY,
    location VARCHAR(30)
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(30),
    gender ENUM('M', 'F'),
    age INT,
    hire_date DATE,
    designation VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id)
        REFERENCES departments (department_id),
    location_id INT,
    FOREIGN KEY (location_id)
        REFERENCES location (location_id)
);

# Add a new column named "email" to the Employees table to store employee email addresses.
ALTER TABLE employees ADD COLUMN email VARCHAR(50);
# Rename the “hire_date” column to “date_of_joining”.
ALTER TABLE employees RENAME COLUMN hire_date TO date_of_joining;
# Drop the “age” column from the Employees table.
ALTER TABLE employees DROP COLUMN age;

# Rename the "Departments" table to "Departments_Info".

RENAME TABLE departments TO departments_info;
RENAME TABLE location TO locations;

# Write an SQL statement to truncate the Employees table.
TRUNCATE TABLE employees;

# Write the SQL statements to drop the Employees table
DROP TABLE employees;






