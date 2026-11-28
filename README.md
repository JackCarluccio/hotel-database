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
* We assume there will only be valid inputs and no malicious activities.
* We assume a bash-script-based front-end system to manipulate data instead of using a fully graphical front end. This was discussed with the class instructor.

### 3. ER Diagram

We derive the following ER relationship using the notation introduced in class:
<img width="1804" height="1368" alt="image" src="https://github.com/user-attachments/assets/83f6a63d-6227-4e1b-80ef-0ec591529604" />



### 4. Relational Schema

Based on the ER diagram, we derive the following schemas (PK = primary key, FK = foreign key):


`rooms`

| Column | Data Type | Key |
|---|---|---|
| room_number | INT | PK |
| model_id | INT | FK → models.model_id |
| resv_id | INT | FK → reservations.resv_id |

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
| phone | VARCHAR(20) | |
| email | VARCHAR(255) | |

---

`payments`

| Column | Data Type | Key |
|---|---|---|
| payment_id | INT | PK |
| payment_information | TEXT | |
| resv_id | INT | FK → reservations.resv_id |

---

`features`

| Column | Data Type | Key |
|---|---|---|
| feature_id | INT | PK |
| name | VARCHAR(100) | |
| description | TEXT | |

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
| request_list | TEXT | |

---


