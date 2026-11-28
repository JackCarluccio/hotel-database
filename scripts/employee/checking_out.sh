#!/usr/bin/env bash

DATE="$1"

# Use todays date unless a date is provided
if [ -z "$DATE" ]; then
    SQL_DATE="CURDATE()"
    echo "Today's parties checking out are:"
else
    SQL_DATE="'$DATE'"
    echo "Parties checking out on $DATE are:"
fi

# Log the reservations that are checking out today
mariadb hotel -e "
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
"
