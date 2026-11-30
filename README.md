# INFSCI1500 Final Project Report - Hotel

### Group members:
* Brandon Yang - Confirming user application requirements, constructing the ER diagram, and deriving schemas. (1-4)
* Jack Carluccio - Building scripts to achieve functionalities and testing. (6-7)
* Yanjia Chen - Proving normal forms of the database and identifying limitations. (5 & 8)

### 1. Identification of Users

We identify the following users:

1. Users (Multiple)
2. Administrator (Single)

### 2. Assumptions

* We assume there will be multiple users trying to make reservations, and one administrator at the hotel to manage all bookings or orders.
* We assume there will be no system crashes or race conditions.
* We assume there will only be valid inputs and no malicious activities.
* We assume a bash-script-based front-end system to manipulate data instead of using a fully graphical front end. This was discussed with the class instructor.

### 3. ER Diagram

We derive the following ER relationship using the notation introduced in class:
<img width="1804" height="1368" alt="image" src="https://github.com/user-attachments/assets/83f6a63d-6227-4e1b-80ef-0ec591529604" />



### 4. Relational Schema

Based on the ER diagram, we derive the following schemas (PK = primary key, FK = foreign key). It includes the table names, column names, data types, and key information. Jack added other possible constraints, such as `UNIQUE` or `AUTO_INCREMENT`, in his actual code.


`rooms`

| Column | Data Type | Key |
|---|---|---|
| room_number | INT | PK |
| model_id | INT | FK → models.model_id |
| resv_id | INT | FK → reservations.resv_id |

`resv_id` refers to the reservation currently occupying the room. This is the only field that defaults to NULL; we assume all other fields are NOT NULL.

---

`models`

| Column | Data Type | Key |
|---|---|---|
| model_id | INT | PK |
| type | VARCHAR(50) | |
| beds | INT | |

---

`reservations`

| Column | Data Type | Key |
|---|---|---|
| resv_id | INT | PK |
| model_id | INT | FK → models.model_id |
| start_date | DATE | |
| end_date | DATE | |
| customer_id | INT | FK → customers.customer_id |

---

`customers`

| Column | Data Type | Key |
|---|---|---|
| customer_id | INT | PK |
| name | VARCHAR(100) | |
| phone | VARCHAR(15) | |
| email | VARCHAR(100) | |

---

`payments`

| Column | Data Type | Key |
|---|---|---|
| payment_id | INT | PK |
| payment_information | VARCHAR(255) | |
| resv_id | INT | FK → reservations.resv_id |

---

`features`

| Column | Data Type | Key |
|---|---|---|
| feature_id | INT | PK |
| name | VARCHAR(100) | |
| description | VARCHAR(255) | |

---

`model_features`

| Column | Data Type | Key |
|---|---|---|
| model_id | INT | FK → models.model_id |
| feature_id | INT | FK → features.feature_id |

**Primary Key:** (model_id, feature_id)

---

`bookings`

| Column | Data Type | Key |
|---|---|---|
| booking_id | INT | PK |
| resv_id | INT | FK → reservations.resv_id |
| room_number | INT | FK → rooms.room_number |

---

`special_requests`

| Column | Data Type | Key |
|---|---|---|
| request_id | INT | PK |
| resv_id | INT | FK → reservations.resv_id |
| request_list | VARCHAR(255) | |

---

### 5. Normal Form Discussion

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

#### models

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


#### features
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

#### model_features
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

#### rooms
```
CREATE TABLE rooms (
    room_number INT PRIMARY KEY,
    model_id INT NOT NULL,
    occupied_reservation_id INT DEFAULT NULL,

    FOREIGN KEY (model_id) REFERENCES models(model_id)
    FOREIGN KEY (occupied_reservation_id) REFERENCES reservations(reservation_id)
);
```
This table has FD: (room_number->model_id,occupied_reservation_id).
Since room_number is the primary key, rooms is in BCNF.
Note: DEFAULT NULL would still not violate BCNF, as occupied_reservation_id
is not X within FD X->Y; it does not determine anything within this table
itself.

#### customers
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


#### reservations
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


#### bookings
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


#### special_requests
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

#### payments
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

### 6. Execution Examples

The system includes many bash scripts which:

Allows customers to:
* Create an account
* Browse all models
* Search for models with criteria
* List features of a certain model or all features in the hotel
* Reserve a room

Allows employees to:
* Check customers in
* Check customers out
* View all customers checking in at a certain date
* View all customers checking out at a certain date
* Find a reservation and special requests
* List all occupied rooms
* Find overdue checkouts
* Record payments

Example workflow for a customer searching and creating a reservation:
![Customer Workflow Example](https://raw.githubusercontent.com/JackCarluccio/hotel-database/main/screenshots/customer_workflow.png "Customer Workflow Example")

Example workflow for an employee searching for parties checking in, and checking in a reservation.
![Employee Check-in Example](https://raw.githubusercontent.com/JackCarluccio/hotel-database/main/screenshots/employee_check_in.png "Employee Check-in Example")

Example workflow for an employee searching for overdue check outs, and checking out a room.
![Employee Check-out Example](https://raw.githubusercontent.com/JackCarluccio/hotel-database/main/screenshots/employee_check_out.png "Employee Check-out Example")

### 7. Testing and Errors

To test the program's various scripts, they were ran with inputs that would cause an inconsistency in the database, such as attempting to create a reservation where there were not enough rooms to satisfy the request. To fix these inconsistencies, additional checks were made before modifying the database, such as verifying the available room count before making a reservation, or making sure a reservation hasnt already been checked in when trying to check it in.

The strict database schema, where all fields but one are NOT NULL adds an additional layer of security since inputs of the wrong type will fail instead of corrupting the database. Furthermore, the scripts themselves have their own checks against null inputs.

The system can correctly detect and handle the follow erroneous cases:
* Creating an account with duplicate information (phone, email)
* Creating a reservation where there is not an available room for the given time range
* Attempting to check in a reservation that has already checked in
* Attempting to check out a reservation that has already checked out

### 8. Limitations


#### Regarding assumptions
There are some trivial limitations if we take in regards our assumptions.
1. Only 1 administrator level
2. Our system does not guarantee immunity with regards to concurrency and race conditions
3. No security in place (assumption that there are no malicious users)
4. No GUI frontend

From our assumption that there are no malicious users, there is currently no
input validation to prevent SQL injections.

Furthermore, expanding on the assumption that there are no malicious
activities, there is no security whatsoever. There is no role-based access
control or authentication system in place. Furthermore, this includes DB
integrity (The I in CIA). Indeed, a malicious user may use queries that cause
the DB to not have integrity. This is quite prominent in the relationship
between reservations and bookings, as there are currently no automated ways to
enforce that a room represented in bookings is consistent with the rooms and
reservations table. For instance, there is no way to enforce that the
Administrator actually assigned a compatible room for a reservation within the
bookings table, there is no way to enforce that no two reservations occupy the
same room (since room_number in bookings is not unique), and there is no way to
_enforce_ (not simply check) that a reservation with a booking may be booked
multiple rooms. A malicious user may cause any one of these issues.

#### Without regarding assumptions
These are ordered, in my opinion, from most "disastrous" to least "disastrous".

##### Reservations are static
The reservation system is currently quite bare. Namely, there are currently no
queries in place for modifying existing reservations, meaning that the
customer's initial reservation acts like a static single source of truth about
that particular customer's intentions. However, in the real world, the customer
may cancel, change, no-show, check out early, or extend their reservation end
date.

Building upon this, the caclulation for room availability may not be accurate
to the whole of customer's intentions, as, again, reservations are static.

##### Administrator Error
A considerable amount of discretion and trust is given to the employees
handling the Administrator role. If the Administrator makes a mistake, it is
possible for DB integrity to be compromised, thereby causing issues as
described above with regards to malicious users.

##### Prices for room models not stored explicitly in database
Prices for rooms are implicitly determined by the payments table.

Prices for specific room models are a dynamic figure that would be
extraordinarily helpful to business if formally modelled in the DB. There are
many business tasks (such as estimating revenue) as well as customer wishes
(choosing for a room model based on cost) that would be very easy if price is
within the models table, thus incurring a significant opportunity cost.


##### Simple Payment system
Payment information is stored as a single string within the payments. In the real
world, payment information is useful to be sorted and organized for business purposes.
Having payment information stored as a single string rather into distinct attributes
such as "amount, date, method" restricts the database, as it cannot perform many
operations that may be useful for the business, such as calculating revenue, efficient
calculation of refunds, or determine failed or pending payments. This can cause a loss
for the business.

##### Customers may be dumb
Customers are identified using the combination of name, phone, and email. In the real
world, there exists customers who are forgetful enough not to remember all three at once.
This can cause service disruption for the customer, thereby requiring the need of
an employee to handle identifying information, instead of the system handling it for
them, thereby causing a loss for the business.
