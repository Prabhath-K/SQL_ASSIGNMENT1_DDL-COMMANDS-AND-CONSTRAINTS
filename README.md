# SQL_ASSIGNMENT1_DDL-COMMANDS-AND-CONSTRAINTS

## Table of contents

- [Part 1 — DDL operations](#part-1--ddl-operations)
- [Part 2 — Constraints](#part-2--constraints)
- [SQL commands: definitions, uses and syntax](#sql-commands-definitions-uses-and-syntax)
- [Constraints and column properties](#constraints-and-column-properties)
- [Data types](#data-types)
- [Database relationships](#database-relationships)
- [Verification and testing](#verification-and-testing)
- [Common errors and solutions](#common-errors-and-solutions)

## Part 1 — DDL operations

### Purpose

Data Definition Language (DDL) is the category of SQL statements used to define, change and remove database objects such as databases and tables. USE selects a database and is not itself a DDL statement.

### Complete SQL script

```sql
# Create and select the database.
CREATE DATABASE employee;
USE employee;

# Create the departments table.
CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY
);

# Create the location table.
CREATE TABLE location (
    location_id INT PRIMARY KEY,
    location VARCHAR(30)
);

# Create the employees table with foreign keys.
CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(30),
    gender ENUM('M', 'F'),
    age INT,
    hire_date DATE,
    designation VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id)
        REFERENCES departments(department_id),
    location_id INT,
    FOREIGN KEY (location_id)
        REFERENCES location(location_id)
);

# Add a column to store employee email addresses.
ALTER TABLE employees ADD COLUMN email VARCHAR(50);

# Rename hire_date to date_of_joining.
ALTER TABLE employees RENAME COLUMN hire_date TO date_of_joining;

# Remove the age column.
ALTER TABLE employees DROP COLUMN age;

# Rename the departments and location tables.
RENAME TABLE departments TO departments_info;
RENAME TABLE location TO locations;

# Remove all records from employees but retain its structure.
TRUNCATE TABLE employees;

# Remove the employees table and its data.
DROP TABLE employees;

# Remove the entire employee database.
DROP DATABASE employee;
```

### Explanation of each operation

| Operation | Purpose / result |
| --- | --- |
| `CREATE DATABASE employee` | Creates an empty database named employee. |
| `USE employee` | Makes employee the current database for unqualified table names. |
| `CREATE TABLE departments` | Creates a department identifier with a primary key and automatic numbering. |
| `CREATE TABLE location` | Creates a table of location identifiers and names. |
| `CREATE TABLE employees` | Creates employee details and links employees to their department and location. |
| `ADD COLUMN email` | Adds an optional email column of up to 50 characters. |
| `RENAME COLUMN hire_date TO date_of_joining` | Changes the column name without removing its existing values. |
| `DROP COLUMN age` | Permanently removes the age column and its stored values. |
| `RENAME TABLE departments TO departments_info` | Changes the department table name; MySQL updates foreign key references to the renamed table. |
| `RENAME TABLE location TO locations` | Changes the location table name. |
| `TRUNCATE TABLE employees` | Removes all rows, retaining the table and its definitions. |
| `DROP TABLE employees` | Removes the employee table, including its rows and definitions. |
| `DROP DATABASE employee` | Removes the database and all remaining tables. |

Part 1 assumes the database does not already exist. If it does, use a different practice database or deliberately remove the old one after backing up its contents. At the end of Part 1, the database no longer exists.

## Part 2 — Constraints

### Purpose

A constraint is a rule enforced by the database to maintain the validity, consistency and integrity of data. This part recreates the original database and applies the required rules. DEFAULT and AUTO_INCREMENT are column features commonly taught alongside constraints.

### Complete corrected SQL script

```sql
# Drop the employee database if it exists and recreate it.
DROP DATABASE IF EXISTS employee;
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
    location_id INT,
    salary NUMERIC(7,2)
);

# Ensure department_id uniquely identifies each department.
# Already satisfied by its PRIMARY KEY.

# Avoid duplicate and null department names.
ALTER TABLE departments ADD CONSTRAINT UNIQUE (department_name);
ALTER TABLE departments MODIFY department_name VARCHAR(100) NOT NULL;

# Automatically generate sequential location identifiers.
ALTER TABLE location MODIFY location_id INT AUTO_INCREMENT;

# Guarantee a distinct employee identifier.
ALTER TABLE employees ADD PRIMARY KEY (employee_id);

# Ensure that the employee name is always provided.
ALTER TABLE employees MODIFY employee_name VARCHAR(50) NOT NULL;

# Ensure employee age is 18 or above when supplied.
ALTER TABLE employees ADD CHECK (age >= 18);

# Automatically assign the current date if hire_date is omitted.
ALTER TABLE employees ADD COLUMN hire_date DATE;
ALTER TABLE employees ALTER COLUMN hire_date SET DEFAULT (CURRENT_DATE());

# Establish links to the respective parent tables.
ALTER TABLE employees ADD FOREIGN KEY (department_id)
    REFERENCES departments(department_id);
ALTER TABLE employees ADD FOREIGN KEY (location_id)
    REFERENCES location(location_id);
```

### Requirements and solutions

| Requirement | SQL feature | Explanation |
| --- | --- | --- |
| Recreate database | `DROP DATABASE IF EXISTS, CREATE DATABASE` | Avoids an error if the old database is absent and creates a fresh database. |
| Unique department ID | `PRIMARY KEY` | Prevents duplicate and NULL department IDs. |
| No duplicate department names | `UNIQUE` | Prevents repeated non-NULL department names. |
| Mandatory department name | `NOT NULL` | Rejects NULL names. |
| Sequential location ID | `AUTO_INCREMENT` | Generates IDs automatically; primary key ensures uniqueness. |
| Distinct employee ID | `PRIMARY KEY` | Rejects duplicate and NULL employee IDs. |
| Mandatory employee name | `NOT NULL` | Rejects NULL employee names. |
| Minimum age of 18 | `CHECK (age >= 18)` | Rejects supplied ages below 18. |
| Current hire date | `DEFAULT (CURRENT_DATE())` | Uses the current server-session date when the column is omitted. |
| Valid department relationship | `FOREIGN KEY` | Non-NULL department IDs must match a department. |
| Valid location relationship | `FOREIGN KEY` | Non-NULL location IDs must match a location. |

### Changes made to the supplied scripts

- Corrected the invalid )on table ending in Part 1 to );.
- Added the missing DROP DATABASE IF EXISTS statement in Part 2.
- Removed the redundant unique constraint on department_id, which already has a primary key.
- Moved foreign key creation to the end of Part 2 so location_id can be modified first without Error 1833.
- Removed troubleshooting-only queries from the main script; they are explained below.
- Preserved the original table names, column data types and the separate ALTER TABLE approach. Part 2 deliberately does not carry over Part 1's renamed tables, email column or dropped age column because it recreates the supplied Part 2 schema.

## SQL commands: definitions, uses and syntax

Syntax templates below use descriptive placeholders such as table_name; replace them with actual names. Square brackets indicate optional syntax, not literal brackets to type.

### 1. CREATE DATABASE

**Definition:** Creates a new database (schema) on the MySQL server.

**Use:** Organizes related tables and other database objects in one named database.

**Syntax:**

```sql
CREATE DATABASE [IF NOT EXISTS] database_name;
```

**Example:** `CREATE DATABASE employee;`

### 2. USE

**Definition:** Selects the default database for the current connection.

**Use:** Allows statements to reference tables without prefixing their database name.

**Syntax:**

```sql
USE database_name;
```

**Example:** `USE employee;`

### 3. CREATE TABLE

**Definition:** Creates a table by specifying its columns, data types and optional constraints.

**Use:** Defines the structure in which records will be stored.

**Syntax:**

```sql
CREATE TABLE table_name (
    column1 datatype [column_options],
    column2 datatype [column_options]
);
```

**Example:**

```sql
CREATE TABLE location (
    location_id INT PRIMARY KEY,
    location VARCHAR(30)
);
```

### 4. ALTER TABLE

**Definition:** Modifies the structure or constraints of an existing table.

**Use:** Adds, removes, renames or modifies columns and constraints without recreating the whole table manually.

**General syntax:** `ALTER TABLE table_name alteration;`

| Operation | Syntax | Use |
| --- | --- | --- |
| `ADD COLUMN` | `ALTER TABLE t ADD COLUMN c datatype;` | Adds a new column. |
| `RENAME COLUMN` | `ALTER TABLE t RENAME COLUMN old_name TO new_name;` | Changes a column name. |
| `DROP COLUMN` | `ALTER TABLE t DROP COLUMN c;` | Removes a column and its values. |
| MODIFY | `ALTER TABLE t MODIFY c datatype column_options;` | Changes the column definition. |
| `ADD CONSTRAINT` | `ALTER TABLE t ADD CONSTRAINT constraint_name constraint_definition;` | Adds a named table constraint. |
| `ALTER COLUMN SET DEFAULT` | `ALTER TABLE t ALTER COLUMN c SET DEFAULT (expression);` | Sets the default for future inserts. |
| `DROP FOREIGN KEY` | `ALTER TABLE t DROP FOREIGN KEY fk_name;` | Removes a foreign key relationship. |

**Examples from the assignment:**

```sql
ALTER TABLE employees ADD COLUMN email VARCHAR(50);
ALTER TABLE employees RENAME COLUMN hire_date TO date_of_joining;
ALTER TABLE employees DROP COLUMN age;
ALTER TABLE employees MODIFY employee_name VARCHAR(50) NOT NULL;
ALTER TABLE departments ADD CONSTRAINT uq_department_name UNIQUE (department_name);
ALTER TABLE employees ALTER COLUMN hire_date SET DEFAULT (CURRENT_DATE());
```

MODIFY requires the column data type and any column attributes that should be retained. The named unique constraint example illustrates optional naming; do not add it again if the unique rule already exists.

### 5. RENAME TABLE

**Definition:** Changes the name of an existing table.

**Use:** Renames a table without deleting its rows.

**Syntax:** `RENAME TABLE old_table_name TO new_table_name;`

**Example:** `RENAME TABLE departments TO departments_info;`

### 6. TRUNCATE TABLE

**Definition:** Removes all rows from a table while retaining its logical structure.

**Use:** Quickly empties a table for reuse; resets its auto-increment counter if present. Does not accept a WHERE clause. MySQL may reject truncating a table referenced by another table's foreign key.

**Syntax:** `TRUNCATE TABLE table_name;`

**Example:** `TRUNCATE TABLE employees;`

### 7. DROP TABLE

**Definition:** Removes a table and its stored records and definitions.

**Use:** Permanently removes an unwanted table.

**Syntax:** `DROP TABLE [IF EXISTS] table_name;`

**Example:** `DROP TABLE employees;`

### 8. DROP DATABASE

**Definition:** Removes a database and its contained database objects.

**Use:** Deletes an entire schema; IF EXISTS avoids an error when it does not exist.

**Syntax:** `DROP DATABASE [IF EXISTS] database_name;`

**Example:** `DROP DATABASE IF EXISTS employee;`

### Difference between DELETE, TRUNCATE and DROP

DELETE is included for comparison; it is not required in the supplied assignment.

| Feature | DELETE | TRUNCATE | DROP TABLE |
| --- | --- | --- | --- |
| SQL category | DML | DDL | DDL |
| Removes | Selected or all rows | All rows | Entire table |
| Retains table | Yes | Yes | No |
| Supports WHERE | Yes | No | No |
| Resets AUTO_INCREMENT | Generally no (InnoDB) | Yes | Table removed |
| Ordinary rollback | Possible in an uncommitted InnoDB transaction | No | No |

### 9. SHOW TABLES

**Definition:** Lists tables and views in the current database.

**Syntax:** `SHOW TABLES [FROM database_name];`

**Example:** `SHOW TABLES;`

**Use:** Confirms that departments, employees and location exist after Part 2.

### 10. DESCRIBE (DESC)

**Definition:** Displays a table's column definitions, including data type, NULL allowance, key indicators, default and extra attributes.

**Syntax:** `DESCRIBE table_name; or DESC table_name;`

**Example:** `DESC location;`

**Use:** Checks whether location_id has auto_increment in the Extra column. It does not display every constraint in detail.

### 11. SHOW CREATE TABLE

**Definition:** Displays the SQL definition MySQL uses to represent an existing table.

**Syntax:** `SHOW CREATE TABLE table_name;`

**Example:** `SHOW CREATE TABLE employees;`

**Use:** Inspects primary keys, foreign keys, checks, defaults and other table properties.

### 12. SELECT, FROM, WHERE and AND

**Definition:** SELECT retrieves data or evaluates expressions. FROM identifies the source table; WHERE filters rows; AND requires all joined conditions to be true.

**Syntax:**

```sql
SELECT column1, column2
FROM table_name
WHERE condition1 AND condition2;
```

**Assignment troubleshooting example:**

```sql
SELECT CONSTRAINT_NAME, COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'employee'
  AND TABLE_NAME = 'employees'
  AND REFERENCED_TABLE_NAME = 'location';
```

information_schema is a metadata schema that exposes information about database objects. KEY_COLUMN_USAGE describes columns involved in key constraints. This query identifies the foreign key name without changing data.

### 13. INSERT INTO

**Definition:** Adds new rows to a table (Data Manipulation Language, DML).

**Syntax:** `INSERT INTO table_name (column1, column2) VALUES (value1, value2);`

**Use:** Tests the constraints in Part 2. This is an optional learning example, not a supplied assignment requirement.

### 14. SQL comments

**Definition:** Notes ignored by MySQL during execution.

```sql
# MySQL single-line comment
-- Standard single-line comment (space after the dashes)
/* Multi-line comment */
```

Comments explain why commands are used and organize the assignment. A semicolon terminates each ordinary SQL statement in the script.

## Constraints and column properties

### PRIMARY KEY

Uniquely identifies each row. It prevents duplicates and NULL values. A table has at most one primary key, which may consist of multiple columns.

```sql
# During table creation (column definition):
employee_id INT PRIMARY KEY

# On an existing table:
ALTER TABLE employees ADD PRIMARY KEY (employee_id);
```

A primary key does not automatically generate numbers unless AUTO_INCREMENT is also specified.

### FOREIGN KEY and REFERENCES

A foreign key is a referential integrity constraint connecting a child table to a parent table. REFERENCES specifies the parent table and referenced column. Non-NULL child values must match an existing parent value. A foreign key can allow duplicates and NULL values unless additional constraints prohibit them.

**Syntax:**

```sql
ALTER TABLE child_table
ADD [CONSTRAINT constraint_name] FOREIGN KEY (child_column)
REFERENCES parent_table(parent_column);
```

**Example:**

```sql
ALTER TABLE employees ADD FOREIGN KEY (department_id)
REFERENCES departments(department_id);
```

The assignment uses matching INT types and references primary keys in both parent tables.

### UNIQUE

Prevents duplicate non-NULL values in a column or column combination. MySQL allows multiple NULL values in a nullable unique column.

```sql
ALTER TABLE departments ADD UNIQUE (department_name);
```

**General syntax:** `ALTER TABLE table_name ADD UNIQUE (column_name);`

### NOT NULL

Requires a non-NULL value in the column. It does not by itself reject empty strings or whitespace.

```sql
ALTER TABLE employees MODIFY employee_name VARCHAR(50) NOT NULL;
```

**General syntax:** `ALTER TABLE table_name MODIFY column_name datatype NOT NULL;`

Combining UNIQUE and NOT NULL on department_name prevents duplicates and missing (NULL) names.

### CHECK

Requires a row value or expression to satisfy a condition. MySQL enforces CHECK constraints from version 8.0.16. A condition that evaluates to FALSE is rejected; UNKNOWN (for example, due to NULL) is accepted.

```sql
ALTER TABLE employees ADD CHECK (age >= 18);
```

**General syntax:** `ALTER TABLE table_name ADD CHECK (condition);`

If age must also be mandatory, add ALTER TABLE employees MODIFY age INT NOT NULL;. This is optional because the supplied script only requires the minimum age check.

### DEFAULT

Specifies the value used when an INSERT omits the column or explicitly requests DEFAULT. It does not generally replace an explicitly supplied NULL or update old rows.

```sql
ALTER TABLE employees
ALTER COLUMN hire_date SET DEFAULT (CURRENT_DATE());
```

**General syntax:** `ALTER TABLE table_name ALTER COLUMN column_name SET DEFAULT (expression);`

CURRENT_DATE() returns the current date in the session time zone. A DATE expression default requires parentheses in this syntax. It can also be defined during creation as hire_date DATE DEFAULT (CURRENT_DATE()).

### AUTO_INCREMENT

Automatically generates numeric identifiers when a new row omits the auto-increment column. It is a column attribute, not a separate uniqueness constraint. A table can have only one auto-increment column, which must be indexed; combining it with a primary key ensures uniqueness. Values normally increase by one with default settings, but deletions, failed inserts and concurrency can cause gaps.

```sql
ALTER TABLE location MODIFY location_id INT AUTO_INCREMENT;
```

**General syntax:** `ALTER TABLE table_name MODIFY column_name integer_type AUTO_INCREMENT;`

### Comparison

| Feature | Main purpose | Assignment example |
| --- | --- | --- |
| `PRIMARY KEY` | Unique, non-NULL row identifier | employee_id |
| `FOREIGN KEY` | Valid relationship | department_id, location_id in employees |
| `UNIQUE` | No duplicate non-NULL values | department_name |
| `NOT NULL` | No missing NULL value | employee_name |
| `CHECK` | Condition validation | age >= 18 |
| `DEFAULT` | Automatic fallback value | hire_date |
| `AUTO_INCREMENT` | Automatic numeric identifier | location_id |

## Data types

A data type defines the kind of value a column can store.

| Type | Definition | Assignment use |
| --- | --- | --- |
| `INT` | Whole number; signed by default | IDs and age |
| `VARCHAR(n)` | Variable-length string of up to n characters | Names, location, designation, email |
| `ENUM('M','F')` | String selected from a declared set of values | Gender (strict SQL mode rejects invalid values; nullable unless restricted) |
| `DATE` | Calendar date, normally displayed as YYYY-MM-DD | hire_date / date_of_joining |
| `NUMERIC(7,2)` | Exact fixed-point number with seven total digits and two after the decimal; synonym of DECIMAL | Salary, e.g. 25000.00; signed range -99999.99 to 99999.99 |

## Database relationships

Part 2 has three tables. departments and location are parent tables; employees is the child table.

```mermaid
erDiagram
    departments o|--o{ employees : contains
    location o|--o{ employees : assigned_to
    departments {
        INT department_id PK
        VARCHAR department_name UK
    }
    location {
        INT location_id PK
        VARCHAR location
    }
    employees {
        INT employee_id PK
        VARCHAR employee_name
        ENUM gender
        INT age
        VARCHAR designation
        INT department_id FK
        INT location_id FK
        NUMERIC salary
        DATE hire_date
    }
```

Each department or location can be associated with zero or many employees. Each employee can reference zero or one department and zero or one location because the foreign key columns are nullable. To require both relationships, additionally make those columns NOT NULL.

### View the EER diagram in MySQL Workbench

1. Finish Part 2 without dropping its database.
2. Select Database > Reverse Engineer (Ctrl+R on Windows).
3. Choose the working connection and enter its credentials if prompted.
4. Select the employee schema, retrieve objects and finish the wizard.
5. Open the generated EER diagram to view the tables and relationship lines.
If live reverse engineering fails, a separate alternative is to save a SQL file containing the final CREATE TABLE definitions (available through SHOW CREATE TABLE), then import it into a Workbench model using File > Import > Reverse Engineer MySQL Create Script. Do not include the destructive Part 1 commands in that model script.

## Verification and testing

### Verify the completed schema

```sql
USE employee;
SHOW TABLES;
DESC departments;
DESC location;
DESC employees;
SHOW CREATE TABLE departments;
SHOW CREATE TABLE location;
SHOW CREATE TABLE employees;
```

**Expected table list:** departments, employees, location.

**Expected location definition (illustrative):**

| Field | Type | Null | Key | Default | Extra |
| --- | --- | --- | --- | --- | --- |
| location_id | int | NO | PRI | NULL | auto_increment |
| location | varchar(30) | YES |  | NULL |  |

### Optional sample inserts

Run these only after Part 2 on a fresh practice database. The assumed IDs of 1 apply to newly created empty parent tables with default auto-increment settings.

```sql
INSERT INTO departments (department_name) VALUES ('IT');
INSERT INTO location (location) VALUES ('Kochi');

INSERT INTO employees
(employee_id, employee_name, gender, age, designation,
 department_id, location_id, salary)
VALUES (101, 'Anu', 'F', 24, 'Developer', 1, 1, 25000.00);

SELECT * FROM employees;
```

**Expected:** employee 101 is inserted, and hire_date contains the current date. SELECT * retrieves every column.

### Optional negative tests

Execute separately; each is expected to fail on the sample database. These are intentional validation errors, not statements to include in the main assignment script.

```sql
# Duplicate department name (UNIQUE).
INSERT INTO departments (department_name) VALUES ('IT');

# Missing department name (NOT NULL).
INSERT INTO departments (department_name) VALUES (NULL);

# Duplicate employee identifier (PRIMARY KEY).
INSERT INTO employees (employee_id, employee_name) VALUES (101, 'Ravi');

# Invalid age (CHECK).
INSERT INTO employees (employee_id, employee_name, age)
VALUES (102, 'Ravi', 17);

# Nonexistent department (FOREIGN KEY, assuming 999 is absent).
INSERT INTO employees (employee_id, employee_name, department_id)
VALUES (103, 'Ravi', 999);
```

## Common errors and solutions

### Error 1833 — Cannot change a column used in a foreign key

**Cause:** The original Part 2 script attempted to modify location.location_id after employees already referenced it.

**Preferred solution:** In a fresh script, apply AUTO_INCREMENT before creating foreign keys, as shown in the corrected Part 2.

**Repair for an existing database:** Find the foreign key name first:

```sql
SELECT CONSTRAINT_NAME, COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = 'employee'
  AND TABLE_NAME = 'employees'
  AND REFERENCED_TABLE_NAME = 'location';
```

The assignment's observed result was employees_ibfk_2. If that foreign key still exists, run these statements in order:

```sql
ALTER TABLE employees DROP FOREIGN KEY employees_ibfk_2;
ALTER TABLE location MODIFY location_id INT AUTO_INCREMENT;
ALTER TABLE employees ADD FOREIGN KEY (location_id)
REFERENCES location(location_id);
```

Dropping a foreign key does not delete its column or records, but temporarily removes referential protection. Avoid concurrent writes during this repair and restore the relationship immediately. Check each step succeeds before continuing. Do not run this repair on top of the completed corrected script unnecessarily.

### Error 1064 — SQL syntax error

**Cause:** Invalid SQL or missing statement separators. The troubleshooting screenshots showed statements being interpreted together, such as SHOW TABLES and SELECT.

**Solution:** End each statement with a semicolon and execute it separately when debugging:

```sql
SHOW TABLES;
SELECT USER(), CURRENT_USER();
```

### Error 1146 — Table does not exist

**Cause:** An incorrect table name, such as employee instead of employees, or a table that has been dropped or renamed.

**Solution:** Run SHOW TABLES; in the correct database and use the exact existing name.

### Access denied for user 'root'@'localhost'

**Cause:** MySQL rejected authentication for a new connection. A working SQL session does not guarantee that a separate reverse-engineering connection has valid saved credentials.

**Troubleshooting queries:**

```sql
SELECT USER(), CURRENT_USER(), @@port, @@hostname;
```

USER() identifies the session's login user and client host; CURRENT_USER() identifies the MySQL account used for authentication. @@port and @@hostname show server variables. In the assignment screenshots, the working account was root@localhost and the SQL editor connection displayed 127.0.0.1:3306.

Use the same working host, port and username in the reverse-engineering connection, clear outdated saved credentials and enter the correct password. The exact cause of the authentication failure was not established. Do not delete the database to fix a login error.
