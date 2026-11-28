# hotel-database SQL queries

## Customer Queries

### browse.sh

To browse all room-models and their features:
```sql
SELECT
    models.model_id AS 'Model ID',
    models.type AS 'Model Type',
    models.beds AS 'Number of Beds',
    GROUP_CONCAT(features.name SEPARATOR ', ') AS 'Features'
FROM models
    LEFT JOIN model_features ON models.model_id = model_features.model_id
    LEFT JOIN features ON model_features.feature_id = features.feature_id
GROUP BY models.model_id;
```

### create_account.sh

To create an account with `NAME`, `PHONE`, and `EMAIL`, and return the `customer_id`:
```sql
INSERT INTO customers (name, phone, email)
VALUES ('$NAME', '$PHONE', '$EMAIL');

SELECT LAST_INSERT_ID();
```

### list_features.sh

To list all features in the hotel:
```sql
SELECT
    features.name AS 'Name',
    features.description AS 'Description'
FROM features;
```

To list all features for a certain `MODEL_ID`:
```sql
SELECT
    features.name AS 'Name',
    features.description AS 'Description'
FROM features
    JOIN model_features ON features.feature_id = model_features.feature_id
WHERE model_features.model_id = $MODEL_ID;
```

### reserve.sh

To get number of available rooms that match `MODEL_ID`, `START_DATE`, and `END_DATE`:
```sql
SELECT
    (
        SELECT COUNT(*)
        FROM rooms
        WHERE model_id = $MODEL_ID
    ) - (
        SELECT COUNT(*)
        FROM reservations
        WHERE model_id = $MODEL_ID
            AND start_date <= '$END_DATE'
            AND end_date >= '$START_DATE'
    );
```

To create a reservation for `CUSTOMER_ID`, `MODEL_ID`, `START_DATE`, and `END_DATE`:
```sql
INSERT INTO reservations (customer_id, model_id, start_date, end_date)
VALUES ($CUSTOMER_ID, $MODEL_ID, '$START_DATE', '$END_DATE');

SELECT LAST_INSERT_ID()
```

To add a special request `REQUEST` for a reservation `RESERVATION_ID`:
```sql
INSERT INTO special_requests (request, reservation_id)
VALUES ('$REQUEST', $RESERVATION_ID);
```

### search.sh

To create a filter that matches all provided features in `FEATURE_LIST`:
```sql
(
    SELECT COUNT(*)
    FROM model_features
    JOIN features ON model_features.feature_id = features.feature_id
    WHERE model_features.model_id = models.model_id
        AND features.name IN ($FEATURE_LIST)
) = $FEATURE_COUNT
```

To search for room-models available from `START_DATE` to `END_DATE` with `FEATURE_FILTER`:
```sql
SELECT
    models.model_id AS 'Model ID',
    models.type AS 'Room Type',
    models.beds AS 'Number of Beds',
    (
        (
            SELECT COUNT(*)
            FROM rooms
            WHERE rooms.model_id = models.model_id
        ) - (
            SELECT COUNT(*)
            FROM reservations
            WHERE reservations.model_id = models.model_id
                AND reservations.start_date <= '$END_DATE'
                AND reservations.end_date >= '$START_DATE'
        )
    ) AS 'Available Rooms'
FROM models
WHERE $FEATURE_FILTER
HAVING \`Available Rooms\` > 0;
```

## Employee Queries

### check_in.sh

To get number of bookings matching `RESERVATION_ID`:
```sql
SELECT COUNT(*)
FROM bookings
WHERE reservation_id = $RESERVATION_ID;
```

To find an available room number for `RESERVATION_ID`:
```sql
SELECT room_number
FROM rooms
WHERE model_id = (
    SELECT model_id
    FROM reservations
    WHERE reservation_id = $RESERVATION_ID
)
AND occupied_reservation_id IS NULL
LIMIT 1;
```

To create a booking for `RESERVATION_ID`
```sql
INSERT INTO bookings (reservation_id, room_number)
VALUES ($RESERVATION_ID, $ROOM_NUMBER);
```

To update a room to mark it occupied:
```sql
UPDATE rooms
SET occupied_reservation_id = $RESERVATION_ID
WHERE room_number = $ROOM_NUMBER;
```

### check_out.sh

To check if `ROOM_NUMBER` is currently occupied:
```sql
SELECT occupied_reservation_id
FROM rooms
WHERE room_number = $ROOM_NUMBER;
```

To mark `ROOM_NUMBER` unoccupied
```sql
UPDATE rooms
SET occupied_reservation_id = NULL
WHERE room_number = $ROOM_NUMBER;
```

### checking_in.sh

To view all reservations checking-in on `SQL_DATE`:
```sql
SELECT
    reservations.reservation_id AS 'Reservation ID',
    customers.name AS 'Customer Name',
    customers.email AS 'Customer Email',
    customers.phone AS 'Customer Phone',
    models.type AS 'Model Type',
    reservations.end_date AS 'Check-out Date',
    IF(rooms.occupied_reservation_id IS NOT NULL, 'Yes', 'No') AS 'Checked In'
FROM reservations
    JOIN customers ON reservations.customer_id = customers.customer_id
    JOIN models ON reservations.model_id = models.model_id
    LEFT JOIN rooms ON reservations.reservation_id = rooms.occupied_reservation_id
WHERE $SQL_DATE = reservations.start_date;
```

### checking_out.sh

To view all reservations checking-out on `SQL_DATE` that had checked-in:
```sql
SELECT
    reservations.reservation_id AS 'Reservation ID',
    customers.name AS 'Customer Name',
    customers.email AS 'Customer Email',
    customers.phone AS 'Customer Phone',
    models.type AS 'Model Type',
    reservations.end_date AS 'Check-out Date',
    IF(rooms.occupied_reservation_id IS NULL, 'Yes', 'No') AS 'Checked Out'
FROM reservations
    JOIN customers ON reservations.customer_id = customers.customer_id
    JOIN models ON reservations.model_id = models.model_id
    LEFT JOIN rooms ON reservations.reservation_id = rooms.occupied_reservation_id
    LEFT JOIN bookings ON reservations.reservation_id = bookings.reservation_id
WHERE $SQL_DATE = DATE_ADD(reservations.end_date, INTERVAL 1 DAY)
    AND bookings.booking_id IS NOT NULL;
```

### find_reservation.sh

To get customer_id with `CUSTOMER_NAME`, `CUSTOMER_PHONE`, and `CUSTOMER_EMAIL`: 
```sql
SELECT customer_id
FROM customers
WHERE name = '$CUSTOMER_NAME'
    AND phone = '$CUSTOMER_PHONE'
    AND email = '$CUSTOMER_EMAIL';
```

To get all reservation_ids by `CUSTOMER_ID` which include `SEARCH_DATE`:
```sql
SELECT reservation_id
FROM reservations
WHERE customer_id = $CUSTOMER_ID
    AND start_date <= '$SEARCH_DATE'
    AND end_date >= '$SEARCH_DATE';
```

To get general information for `RESERVATION_ID`:
```sql
SELECT
    type AS 'Model Type',
    start_date AS 'Start Date',
    end_date AS 'End Date'
FROM reservations
    JOIN models ON reservations.model_id = models.model_id
WHERE reservation_id = $RESERVATION_ID;
```

To get special requests for `RESERVATION_ID`
```sql
SELECT
    request AS 'Special Request'
FROM special_requests
WHERE reservation_id = $RESERVATION_ID;
```

### occupied_rooms.sh

To view general information about occupied rooms:
```sql
SELECT
    rooms.room_number AS 'Room Number',
    customers.name AS 'Customer Name',
    customers.phone AS 'Customer Phone',
    customers.email AS 'Customer Email',
    models.type AS 'Model Type',
    reservations.start_date AS 'Check-in Date',
    reservations.end_date AS 'Check-out Date'
FROM rooms
    JOIN reservations ON rooms.occupied_reservation_id = reservations.reservation_id
    JOIN customers ON reservations.customer_id = customers.customer_id
    JOIN models ON rooms.model_id = models.model_id
WHERE rooms.occupied_reservation_id IS NOT NULL;
```

### overdue_checkouts.sh

To view parties that are overdue in checking-out:
```sql
SELECT
    rooms.room_number AS 'Room Number',
    customers.name AS 'Customer Name',
    customers.phone AS 'Customer Phone',
    customers.email AS 'Customer Email',
    models.type AS 'Model Type',
    reservations.start_date AS 'Check-in Date',
    reservations.end_date AS 'Check-out Date'
FROM rooms
    JOIN reservations ON rooms.occupied_reservation_id = reservations.reservation_id
    JOIN customers ON reservations.customer_id = customers.customer_id
    JOIN models ON rooms.model_id = models.model_id
WHERE rooms.occupied_reservation_id IS NOT NULL
    AND reservations.end_date < DATE_SUB(CURDATE(), INTERVAL 1 DAY);
```

### record_payment.sh

To make sure `RESERVATION_ID` exists:
```sql
SELECT COUNT(*)
FROM reservations
WHERE reservation_id = $RESERVATION_ID;
```

To record a payment with `RESERVATION_ID` and `PAYMENT_INFORMATION`:
```sql
INSERT INTO payments (reservation_id, payment_information)
VALUES ($RESERVATION_ID, '$PAYMENT_INFORMATION');
```

## Setup Queries

### tables.sh

To create models table:
```sql
CREATE TABLE models (
    model_id INT PRIMARY KEY AUTO_INCREMENT,
    type VARCHAR(50) NOT NULL,
    beds INT NOT NULL
);
```

To create features table:
```sql
CREATE TABLE features (
    feature_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);
```

To create table model_features:
```sql
CREATE TABLE model_features (
    model_id INT NOT NULL,
    feature_id INT NOT NULL,
    PRIMARY KEY (model_id, feature_id),

    FOREIGN KEY (model_id) REFERENCES models(model_id),
    FOREIGN KEY (feature_id) REFERENCES features(feature_id)
);
```

To create table customers:
```sql
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE
);
```

To create table reservations:
```sql
CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    model_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (model_id) REFERENCES models(model_id)
);
```

To create table rooms:
```sql
CREATE TABLE rooms (
    room_number INT PRIMARY KEY,
    model_id INT NOT NULL,
    occupied_reservation_id INT DEFAULT NULL,

    FOREIGN KEY (model_id) REFERENCES models(model_id),
    FOREIGN KEY (occupied_reservation_id) REFERENCES reservations(reservation_id)
);
```

To create table bookings:
```sql
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    reservation_id INT NOT NULL,
    room_number INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id),
    FOREIGN KEY (room_number) REFERENCES rooms(room_number)
);
```

To create table special_requests:
```sql
CREATE TABLE special_requests (
    request_id INT PRIMARY KEY AUTO_INCREMENT,
    request VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)  
);
```

To create table payments:
```sql
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    payment_information VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
);
```

### populate.sh

To populate some features:
```sql
INSERT INTO features (name, description) VALUES
    ('Wi-Fi', 'High-speed wireless internet access'),
    ('Air Conditioning', 'Climate control for comfort'),
    ('Mini Bar', 'A small refrigerator stocked with beverages and snacks'),
    ('Room Service', 'In-room dining service available 24/7'),
    ('Flat Screen TV', 'Television with cable and streaming options'),
    ('Safe', 'Secure storage for valuables'),
    ('Balcony', 'Private outdoor space with seating'),
    ('Jacuzzi', 'Hot tub for relaxation');
```

To populate some models:
```sql
INSERT INTO models (type, beds) VALUES
    ('Standard', 1),
    ('Standard', 2),
    ('Deluxe', 1),
    ('Deluxe', 2),
    ('Suite', 1),
    ('Suite', 2),
    ('Penthouse', 3),
    ('Penthouse', 4);
```

To populate some model_features:
```sql
INSERT INTO model_features (model_id, feature_id) VALUES
    (1, 1), (1, 2), (1, 5), (1, 6),
    (2, 1), (2, 2), (2, 5), (2, 6),
    (3, 1), (3, 2), (3, 3), (3, 4), (3, 5), (3, 6),
    (4, 1), (4, 2), (4, 3), (4, 4), (4, 5), (4, 6),
    (5, 1), (5, 2), (5, 3), (5, 4), (5, 5), (5, 6),
    (6, 1), (6, 2), (6, 3), (6, 4), (6, 5), (6, 6),
    (7, 1), (7, 2), (7, 3), (7, 4), (7, 5), (7, 6), (7, 7), (7, 8),
    (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 6), (8, 7), (8, 8);
```

To populate some rooms:
```sql
INSERT INTO rooms (room_number, model_id) VALUES
    (101, 1), (102, 1), (103, 2), (104, 2),
    (201, 3), (202, 3), (203, 4), (204, 4),
    (301, 5), (302, 5), (303, 6), (304, 6),
    (401, 7), (402, 7), (403, 8), (404, 8);
```

### setup.sh

To clear and create database "hotel":
```sql
DROP DATABASE IF EXISTS hotel;
CREATE DATABASE hotel;
USE hotel;
```
