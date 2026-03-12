-- ============================================================
-- KEMPT Event Organiser Database — MySQL / MariaDB compatible
-- Module: Introduction to Databases
-- Platform: MySQL 8.0+ / MariaDB
-- Author: Dumitru Gafincu
--
-- Converted from Oracle SQL (schema.sql).
-- Key differences from the Oracle version:
--   VARCHAR2       → VARCHAR
--   NUMBER         → INT or DECIMAL
--   GENERATED ALWAYS AS IDENTITY → AUTO_INCREMENT
--   DEFAULT SYSDATE             → DEFAULT CURRENT_DATE
--   DATE '...'                  → '...'
-- ============================================================


-- ============================================================
-- TABLE CREATION
-- ============================================================

-- Customers who book events
CREATE TABLE CUSTOMERS (
    CUSTOMER_ID     INT             NOT NULL AUTO_INCREMENT PRIMARY KEY,
    NAME            VARCHAR(100)    NOT NULL,
    ADDRESS         VARCHAR(200)    NOT NULL,
    MOBILE_NUMBER   VARCHAR(20)     NOT NULL
);

-- Events offered by KEMPT (kids' entertainment)
-- Free events have PRICE_PER_CUSTOMER = 0; paid events typically charge £4 per entry
CREATE TABLE EVENTS (
    EVENT_NUMBER            INT             PRIMARY KEY,
    EVENT_NAME              VARCHAR(100)    NOT NULL,
    DESCRIPTION             VARCHAR(500),
    LOCATION                VARCHAR(100)    NOT NULL,
    APPROXIMATE_DURATION    VARCHAR(50),
    PRICE_PER_CUSTOMER      DECIMAL(6,2)    DEFAULT 4.00,
    STAFF_MEMBER            VARCHAR(100)    DEFAULT 'Mr. Johnny',
    PREREQUISITE            VARCHAR(200)
);

-- Bookings made by customers (one booking can include multiple events)
CREATE TABLE BOOKINGS (
    BOOKING_ID          VARCHAR(10)     PRIMARY KEY,
    CUSTOMER_ID         INT,
    BOOKING_DATE        DATE            DEFAULT (CURRENT_DATE),
    NUMBER_OF_BOOKINGS  INT             NOT NULL,
    TOTAL_COST          DECIMAL(8,2)    DEFAULT 4.00,
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMERS(CUSTOMER_ID)
);

-- Junction table resolving the many-to-many relationship between BOOKINGS and EVENTS
CREATE TABLE EVENT_BOOKING (
    BOOKING_ID      VARCHAR(10),
    EVENT_NUMBER    INT,
    PRIMARY KEY (BOOKING_ID, EVENT_NUMBER),
    FOREIGN KEY (BOOKING_ID)    REFERENCES BOOKINGS(BOOKING_ID),
    FOREIGN KEY (EVENT_NUMBER)  REFERENCES EVENTS(EVENT_NUMBER)
);


-- ============================================================
-- SAMPLE DATA (INSERT)
-- ============================================================

INSERT INTO CUSTOMERS (NAME, ADDRESS, MOBILE_NUMBER) VALUES ('Sarah Thompson', '14 Elm Street, London, E1 4AB', '07700900001');
INSERT INTO CUSTOMERS (NAME, ADDRESS, MOBILE_NUMBER) VALUES ('James Patel', '32 Oak Avenue, Manchester, M2 6XY', '07911123456');
INSERT INTO CUSTOMERS (NAME, ADDRESS, MOBILE_NUMBER) VALUES ('Emily Clarke', '7 Birch Road, Birmingham, B3 9PQ', '07800654321');

-- Free events (PRICE_PER_CUSTOMER = 0) are included with every booking automatically
INSERT INTO EVENTS (EVENT_NUMBER, EVENT_NAME, DESCRIPTION, LOCATION, APPROXIMATE_DURATION, PRICE_PER_CUSTOMER, STAFF_MEMBER, PREREQUISITE)
VALUES (1, 'Rocket Launcher', 'Build and launch model rockets', 'Riverside Park, London', '2 hours', 4.00, 'Mr. Johnny', NULL);

INSERT INTO EVENTS (EVENT_NUMBER, EVENT_NAME, DESCRIPTION, LOCATION, APPROXIMATE_DURATION, PRICE_PER_CUSTOMER, STAFF_MEMBER, PREREQUISITE)
VALUES (2, 'Magic Show', 'Interactive magic performance for kids', 'Community Hall, Manchester', '90 minutes', 4.00, 'Ms. Patel', NULL);

INSERT INTO EVENTS (EVENT_NUMBER, EVENT_NAME, DESCRIPTION, LOCATION, APPROXIMATE_DURATION, PRICE_PER_CUSTOMER, STAFF_MEMBER, PREREQUISITE)
VALUES (3, 'Art Workshop', 'Painting and craft activities', 'Art Centre, Leeds', '2.5 hours', 0, 'Mr. Johnny', NULL);

INSERT INTO EVENTS (EVENT_NUMBER, EVENT_NAME, DESCRIPTION, LOCATION, APPROXIMATE_DURATION, PRICE_PER_CUSTOMER, STAFF_MEMBER, PREREQUISITE)
VALUES (4, 'Science Lab', 'Hands-on science experiments', 'Discovery Centre, London', '3 hours', 4.00, 'Dr. Reeves', 'Age 7+');

-- B001: Sarah books Rocket Launcher + Magic Show (2 paid events = £8.00)
INSERT INTO BOOKINGS (BOOKING_ID, CUSTOMER_ID, BOOKING_DATE, NUMBER_OF_BOOKINGS, TOTAL_COST)
VALUES ('B001', 1, '2023-04-21', 2, 8.00);

-- B002: James books Science Lab + Art Workshop (1 paid + 1 free = £4.00)
INSERT INTO BOOKINGS (BOOKING_ID, CUSTOMER_ID, BOOKING_DATE, NUMBER_OF_BOOKINGS, TOTAL_COST)
VALUES ('B002', 2, '2023-04-22', 2, 4.00);

-- B003: Emily books Rocket Launcher only (1 paid event = £4.00)
INSERT INTO BOOKINGS (BOOKING_ID, CUSTOMER_ID, BOOKING_DATE, NUMBER_OF_BOOKINGS, TOTAL_COST)
VALUES ('B003', 3, '2023-04-23', 1, 4.00);

INSERT INTO EVENT_BOOKING (BOOKING_ID, EVENT_NUMBER) VALUES ('B001', 1);
INSERT INTO EVENT_BOOKING (BOOKING_ID, EVENT_NUMBER) VALUES ('B001', 2);
INSERT INTO EVENT_BOOKING (BOOKING_ID, EVENT_NUMBER) VALUES ('B002', 3);
INSERT INTO EVENT_BOOKING (BOOKING_ID, EVENT_NUMBER) VALUES ('B002', 4);
INSERT INTO EVENT_BOOKING (BOOKING_ID, EVENT_NUMBER) VALUES ('B003', 1);


-- ============================================================
-- SAMPLE SELECT QUERIES
-- ============================================================

-- Search: event details by event name
SELECT EVENT_NUMBER, EVENT_NAME, LOCATION, PRICE_PER_CUSTOMER
FROM EVENTS
WHERE EVENT_NAME = 'Rocket Launcher';

-- Search: events filtered by price
SELECT EVENT_NUMBER, EVENT_NAME, PRICE_PER_CUSTOMER
FROM EVENTS
WHERE PRICE_PER_CUSTOMER <= 4;

-- Search: booking details for a specific customer
SELECT B.BOOKING_ID, B.BOOKING_DATE, B.TOTAL_COST, E.EVENT_NAME
FROM BOOKINGS B
JOIN EVENT_BOOKING EB ON B.BOOKING_ID = EB.BOOKING_ID
JOIN EVENTS E ON EB.EVENT_NUMBER = E.EVENT_NUMBER
WHERE B.CUSTOMER_ID = 1;

-- Search: bookings on a specific date
SELECT B.BOOKING_ID, C.NAME, B.TOTAL_COST
FROM BOOKINGS B
JOIN CUSTOMERS C ON B.CUSTOMER_ID = C.CUSTOMER_ID
WHERE B.BOOKING_DATE = '2023-04-21';

-- Statistics: total bookings and total revenue
SELECT COUNT(BOOKING_ID) AS TOTAL_BOOKINGS, SUM(TOTAL_COST) AS SALES
FROM BOOKINGS;


-- ============================================================
-- SAMPLE UPDATE QUERIES
-- ============================================================

-- Update price for a specific event
UPDATE EVENTS
SET PRICE_PER_CUSTOMER = 6.00
WHERE EVENT_NAME = 'Rocket Launcher';

-- Add STAFF_MEMBER column (ALTER TABLE — performed after initial implementation)
ALTER TABLE EVENTS ADD COLUMN STAFF_MEMBER VARCHAR(100) DEFAULT 'Mr. Johnny';

-- Add PREREQUISITE column
ALTER TABLE EVENTS ADD COLUMN PREREQUISITE VARCHAR(200);

-- Fix a column naming error (MySQL 8.0+ syntax)
ALTER TABLE BOOKINGS RENAME COLUMN BOOKIND_ID TO BOOKING_ID;


-- ============================================================
-- DELETE EXAMPLE (booking cancellation)
-- Disable FK checks before cascading deletes, re-enable after
-- ============================================================

SET FOREIGN_KEY_CHECKS = 0;
DELETE FROM EVENT_BOOKING WHERE BOOKING_ID = 'B012';
DELETE FROM BOOKINGS WHERE BOOKING_ID = 'B012';
DELETE FROM CUSTOMERS WHERE CUSTOMER_ID = 1;
SET FOREIGN_KEY_CHECKS = 1;
