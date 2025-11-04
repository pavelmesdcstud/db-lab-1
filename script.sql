-- Drop all tables
DROP TABLE IF EXISTS branches CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS car_categories CASCADE;
DROP TABLE IF EXISTS cars CASCADE;
DROP TABLE IF EXISTS customers CASCADE;
DROP TABLE IF EXISTS rentals CASCADE;
DROP TABLE IF EXISTS payments CASCADE;

-- Table to store rental branch information
CREATE TABLE branches
(
    branch_id    SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    address      TEXT         NOT NULL,
    phone_number VARCHAR(20) UNIQUE
);

-- Table to store employee information, including a manager hierarchy
CREATE TABLE employees
(
    employee_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    position    VARCHAR(50) NOT NULL,
    branch_id   INT         NOT NULL,
    manager_id  INT,
    CONSTRAINT fk_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id),
    CONSTRAINT fk_manager FOREIGN KEY (manager_id) REFERENCES employees (employee_id)
);

-- Table to store different categories of cars and their base rates
CREATE TABLE car_categories
(
    category_id SERIAL PRIMARY KEY,
    name        VARCHAR(50) NOT NULL UNIQUE,
    description TEXT
);

-- Table to store information about each car
CREATE TABLE cars
(
    car_id              SERIAL PRIMARY KEY,
    registration_number VARCHAR(20)  NOT NULL UNIQUE,
    model               VARCHAR(100) NOT NULL,
    year                INT          NOT NULL,
    status              VARCHAR(20)  NOT NULL DEFAULT 'available',
    category_id         INT          NOT NULL,
    current_branch_id   INT          NOT NULL,
    CONSTRAINT fk_category FOREIGN KEY (category_id) REFERENCES car_categories (category_id),
    CONSTRAINT fk_current_branch FOREIGN KEY (current_branch_id) REFERENCES branches (branch_id),
    CONSTRAINT chk_car_status CHECK (status IN ('available', 'rented', 'maintenance'))
);

-- Table to store customer details
CREATE TABLE customers
(
    customer_id  SERIAL PRIMARY KEY,
    first_name   VARCHAR(50)  NOT NULL,
    last_name    VARCHAR(50)  NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    phone_number VARCHAR(20)  NOT NULL UNIQUE,
    address      TEXT         NOT NULL
);

-- Table to store rental contract information (linking customers and cars)
CREATE TABLE rentals
(
    rental_id         SERIAL PRIMARY KEY,
    customer_id       INT  NOT NULL,
    car_id            INT  NOT NULL,
    start_date        DATE NOT NULL,
    return_date       DATE,
    total_amount      NUMERIC(10, 2),
    pickup_branch_id  INT  NOT NULL,
    dropoff_branch_id INT,
    CONSTRAINT fk_customer FOREIGN KEY (customer_id) REFERENCES customers (customer_id),
    CONSTRAINT fk_car FOREIGN KEY (car_id) REFERENCES cars (car_id),
    CONSTRAINT fk_pickup_branch FOREIGN KEY (pickup_branch_id) REFERENCES branches (branch_id),
    CONSTRAINT fk_dropoff_branch FOREIGN KEY (dropoff_branch_id) REFERENCES branches (branch_id),
    CONSTRAINT chk_dates CHECK (return_date IS NULL OR return_date >= start_date)
);

-- Table to store payment records for each rental
CREATE TABLE payments
(
    payment_id     SERIAL PRIMARY KEY,
    rental_id      INT                      NOT NULL,
    payment_date   TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount         NUMERIC(10, 2)           NOT NULL,
    payment_method VARCHAR(20)              NOT NULL,
    CONSTRAINT fk_rental FOREIGN KEY (rental_id) REFERENCES rentals (rental_id) ON DELETE CASCADE,
    CONSTRAINT chk_payment_method CHECK (payment_method IN ('Credit Card', 'Debit Card', 'Cash', 'Online')),
    CONSTRAINT chk_amount CHECK (amount > 0)
);
