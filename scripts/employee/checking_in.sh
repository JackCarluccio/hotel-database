#!/usr/bin/env bash

DATE="$1"

# Use todays date unless a date is provided
if [ -z "$DATE" ]; then
    SQL_DATE="CURDATE()"
    echo "Today's parties checking in are:"
else
    SQL_DATE="'$DATE'"
    echo "Parties checking in on $DATE are:"
fi

# Log the reservations that are checking in today
mariadb hotel -e "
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
"
