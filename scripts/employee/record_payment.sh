#!/usr/bin/env bash

RESERVATION_ID="$1"
PAYMENT_INFORMATION="$2"

if [ -z "$RESERVATION_ID" ] || [ -z "$PAYMENT_INFORMATION" ]; then
    echo -e "Usage: $0 <reservation_id> <payment_information>"
    exit 1
fi

RESERVATION_EXISTS=$(mariadb hotel -N -B -e "
    SELECT COUNT(*)
    FROM reservations
    WHERE reservation_id = $RESERVATION_ID;
")

if [ "$RESERVATION_EXISTS" -eq 0 ]; then
    echo -e "No reservation found with ID $RESERVATION_ID."
    exit 1
fi

mariadb hotel -e "
    INSERT INTO payments (reservation_id, payment_information)
    VALUES ($RESERVATION_ID, '$PAYMENT_INFORMATION');
"
