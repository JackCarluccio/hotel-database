#!/usr/bin/env bash

CUSTOMER_NAME="$1"
CUSTOMER_PHONE="$2"
CUSTOMER_EMAIL="$3"
SEARCH_DATE="$4"

if [ -z "$CUSTOMER_NAME" ] || [ -z "$CUSTOMER_PHONE" ] || [ -z "$CUSTOMER_EMAIL" ] || [ -z "$SEARCH_DATE" ]; then
    echo -e "Usage: $0 <customer_name> <customer_phone> <customer_email> <search_date>"
    exit 1
fi

CUSTOMER_ID=$(mariadb hotel -N -B -e "
    SELECT customer_id
    FROM customers
    WHERE name = '$CUSTOMER_NAME'
        AND phone = '$CUSTOMER_PHONE'
        AND email = '$CUSTOMER_EMAIL';
")

if [ -z "$CUSTOMER_ID" ]; then
    echo -e "No customer found with the provided information."
    exit 1
fi

RESERVATION_IDS=$(mariadb hotel -N -B -e "
    SELECT reservation_id
    FROM reservations
    WHERE customer_id = $CUSTOMER_ID
        AND start_date <= '$SEARCH_DATE'
        AND end_date >= '$SEARCH_DATE'
    ;
")

if [ -z "$RESERVATION_IDS" ]; then
    echo -e "No reservations found for customer ID $CUSTOMER_ID."
    exit 0
fi

for RESERVATION_ID in $RESERVATION_IDS; do
    echo -e "\nInformation for reservation ID: $RESERVATION_ID"
    
    mariadb hotel -e "
        SELECT
            type AS 'Model Type',
            start_date AS 'Start Date',
            end_date AS 'End Date'
        FROM reservations
            JOIN models ON reservations.model_id = models.model_id
        WHERE reservation_id = $RESERVATION_ID;
    "

    mariadb hotel -e "
        SELECT
            request AS 'Special Request'
        FROM special_requests
        WHERE reservation_id = $RESERVATION_ID;
    "
done
