# INFSCI1500 Final Project Report - Hotel

### Group members:
* Brandon Yang
* Jack Carluccio
* Yanjia Chen

### 1. Identification of Users

We identify the following users:

1. Users (Multiple)
2. Administrator (Single)

### 2. Assumptions

* We assume there will be multiple users trying to make reservations, and one administrator at the hotel to manage all bookings or orders.
* We assume there will be no system crashes or race conditions.

### 3. ER Diagram

### 4. Relational Schema

We derive the following (PK = primary key, FK = foreign key):

**Table Name:** `room`

| Column | Key |
|---|---|
| room_number | PK |
| model_id | FK → models.model_id |

**Table Name:** `models`

| Column | Key |
|---|---|
| model_id | PK |
| type | |
| beds | |

**Table Name:** `reservation`

| Column | Key |
|---|---|
| resv_id | PK |
| model_id | FK → models.model_id |
| start_date | |
| end_date | |
| customer_id | FK → customer.customer_id |


**Table Name:** `customer`

| Column | Key |
|---|---|
| customer_id | PK |
| name | |
| phone | |
| email | |


**Table Name:** `payments`

| Column | Key |
|---|---|
| payment_id | PK |
| payment_information | |
| resv_id | FK → reservation.resv_id |
| type | |


**Table Name:** `features`

| Column | Key |
|---|---|
| feature_id | PK |
| name | |
| description | |


**Table Name:** `booking`

| Column | Key |
|---|---|
| booking_id | PK |
| resv_id | FK → reservation.resv_id |
| room_number | FK → room.room_number |


**Table Name:** `special_request`

| Column | Key |
|---|---|
| request_id | PK |
| resv_id | FK → reservation.resv_id |
| request_list | |

### 5. 


