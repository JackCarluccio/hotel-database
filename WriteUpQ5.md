From `scripts/setup/tables.sh`, we have:

```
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

CREATE TABLE rooms (
    room_number INT PRIMARY KEY,
    model_id INT NOT NULL,

    FOREIGN KEY (model_id) REFERENCES models(model_id)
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
```

We claim that each table in the schema is normalized.
This means that and that all tables (Relations) are in either BCNF or 3NF.

Definitions and review:
A FD X->Y means: if 2 rows have the same value for attribute X, then they
they must have the same value for attribute (Y).

A FD X->Y is trivial (meaning it is satisfied for all instances of a relation)
if Y is a subset of X.

A relation R is in 3NF if for all FD X->A in F+ of R,
one of the following is true: 
(a). X is a superkey
(b). All attributes a in A belongs to a candidate key for R (not necessarily the same candidate key)
(c). X->A is trivial

A relation R is in BCNF if for all FD X->A, X is a superkey OR X->A is trivial.
(Essentially meaning that condition (b) of 3NF is not valid for BCNF).

## models

```
CREATE TABLE models (
    model_id INT PRIMARY KEY AUTO_INCREMENT,
    type VARCHAR(50) NOT NULL,
    beds INT NOT NULL
);
```
We have the closure of F = {model_id -> type,beds}. F is also equal to its
closure F+.

model_id is the primary key, therefore it is a superkey.
Therefore, this relation is in BCNF.


## features
```
CREATE TABLE features (
    feature_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255) NOT NULL
);
```
We have the functional dependencies 
F = {(feature_id->name, description), {name->feature_id, description}}

Both feature_id and name are candidate keys, therefore both are superkeys. Therefore
features is in BCNF.

## model_features
```
CREATE TABLE model_features (
    model_id INT NOT NULL,
    feature_id INT NOT NULL,
    PRIMARY KEY (model_id, feature_id),

    FOREIGN KEY (model_id) REFERENCES models(model_id),
    FOREIGN KEY (feature_id) REFERENCES features(feature_id)
);
```
This is a table representing a many-to-many relationship.
One model may have many features, and one feature may belong to many models.
All attributes are contained within the primary key. Namely, this table
has the functional dependency model_id,feature_id-> model_id,feature_id, which
is trivial. Therefore, this is in BCNF.

## rooms
```
CREATE TABLE rooms (
    room_number INT PRIMARY KEY,
    model_id INT NOT NULL,

    FOREIGN KEY (model_id) REFERENCES models(model_id)
);
```

This table has FD: room_number->model_id.
Since room_number is the primary key, rooms is in BCNF.


## customers
```
CREATE TABLE customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE
);
```
We have the functional dependencies
(customer_id -> name,phone,email), (phone -> customer_id,name,email),
(email -> customer_id,name,phone)

All 3 attributes in this table are candidate keys for customers, therefore
this table is in BCNF


## reservations
```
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

We have the FD
reservation_id -> customer_id,model_id,start_date,end_date

reservation_id is the primary key => BCNF.


## bookings
```
CREATE TABLE bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    reservation_id INT NOT NULL,
    room_number INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id),
    FOREIGN KEY (room_number) REFERENCES rooms(room_number)
);
```

FD = {booking_id -> reservation_id,room_number}

Since booking_id is the primary key, bookings is in BCNF.


## special_requests
```
CREATE TABLE special_requests (
    request_id INT PRIMARY KEY AUTO_INCREMENT,
    request VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
);
```
FD = {request_id -> request,reservation}
Since request_id is the primary key, special_requests is in BCNF.

## payments
```
CREATE TABLE payments (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    payment_information VARCHAR(255) NOT NULL,
    reservation_id INT NOT NULL,

    FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
);
```
FD = {payment_id -> payment_information,reservation_id}
Since payment_id is the primary key, payments is in BCNF.


Thus, all relations (tables) in our schema is in BCNF, therefore there is no
redudancy that can be avoided using normalization.
