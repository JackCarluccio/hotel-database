#!/usr/bin/env bash

echo -e "Occupied rooms:"

mariadb hotel -e "
    SELECT
        rooms.room_number AS 'Room Number',
        customers.name AS 'Customer Name',
        customers.phone AS 'Customer Phone',
        customers.email AS 'Customer Email',
        models.type AS 'Model Type',
        reservations.start_date AS 'Check-in Date',
        DATE_ADD(reservations.end_date, INTERVAL 1 DAY) AS 'Check-out Date'
    FROM rooms
        JOIN reservations ON rooms.occupied_reservation_id = reservations.reservation_id
        JOIN customers ON reservations.customer_id = customers.customer_id
        JOIN models ON rooms.model_id = models.model_id
    WHERE rooms.occupied_reservation_id IS NOT NULL;
"
