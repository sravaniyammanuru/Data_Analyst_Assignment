-- Clinic Management System - Schema Setup

CREATE TABLE clinics (
    cid          VARCHAR(50) PRIMARY KEY,
    clinic_name  VARCHAR(255),
    city         VARCHAR(255),
    state        VARCHAR(255),
    country      VARCHAR(255)
);

CREATE TABLE customer (
    uid     VARCHAR(50) PRIMARY KEY,
    name    VARCHAR(255),
    mobile  VARCHAR(50)
);

CREATE TABLE clinic_sales (
    oid           VARCHAR(50) PRIMARY KEY,
    uid           VARCHAR(50),
    cid           VARCHAR(50),
    amount        DECIMAL(12,2),
    datetime      DATETIME,
    sales_channel VARCHAR(100),
    CONSTRAINT fk_sales_customer
        FOREIGN KEY (uid) REFERENCES customer (uid),
    CONSTRAINT fk_sales_clinic
        FOREIGN KEY (cid) REFERENCES clinics (cid)
);

CREATE TABLE expenses (
    eid         VARCHAR(50) PRIMARY KEY,
    cid         VARCHAR(50),
    description VARCHAR(255),
    amount      DECIMAL(12,2),
    datetime    DATETIME,
    CONSTRAINT fk_expenses_clinic
        FOREIGN KEY (cid) REFERENCES clinics (cid)
);

-- Sample Inserts (illustrative)

INSERT INTO clinics (cid, clinic_name, city, state, country)
VALUES ('cnc-0100001', 'XYZ clinic', 'lorem', 'ipsum', 'dolor');

INSERT INTO customer (uid, name, mobile)
VALUES ('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX');

INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel)
VALUES ('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999.00, '2021-09-23 12:03:22', 'sodat');

INSERT INTO expenses (eid, cid, description, amount, datetime)
VALUES ('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557.00, '2021-09-23 07:36:48');


