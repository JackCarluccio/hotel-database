#!/usr/bin/env bash

mariadb hotel<<EOF

CREATE TABLE models (
    model_id INT PRIMARY KEY AUTO_INCREMENT,
    type VARCHAR(50) NOT NULL,
    beds INT NOT NULL
);

CREATE TABLE features (
    feature_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);

CREATE TABLE model_features (
    model_id INT NOT NULL,
    feature_id INT NOT NULL,
    PRIMARY KEY (model_id, feature_id),

    FOREIGN KEY (model_id) REFERENCES models(model_id),
    FOREIGN KEY (feature_id) REFERENCES features(feature_id)
);

CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE reservations (
    reservation_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT NOT NULL,
    model_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (model_id) REFERENCES models(model_id)
);

CREATE TABLE rooms (
    room_number INT PRIMARY KEY,
    model_id INT NOT NULL,
    occupied_reservation_id INT DEFAULT NULL,

    FOREIGN KEY (model_id) REFERENCES models(model_id),
    FOREIGN KEY (occupied_reservation_id) REFERENCES reservations(reservation_id)
);

CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    reservation_id INT NOT NULL,
    room_number INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id),
    FOREIGN KEY (room_number) REFERENCES rooms(room_number)
);

CREATE TABLE special_requests (
    request_id INT PRIMARY KEY AUTO_INCREMENT,
    request VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)  
);

CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    payment_information VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
);

EOF
