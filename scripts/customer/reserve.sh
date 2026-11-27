#!/usr/bin/env bash

CUSTOMER_ID="$1"
START_DATE="$2"
END_DATE="$3"
MODEL_ID="$4"

# Get number of available rooms for this query
AVAILABLE=$(mariadb hotel -N -B -e "
    SELECT
        (
            SELECT COUNT(*)
            FROM rooms
            WHERE model_id = $MODEL_ID
        )
        -
        (
            SELECT COUNT(*)
            FROM reservations
            WHERE model_id = $MODEL_ID
                AND start_date <= '$END_DATE'
                AND end_date >= '$START_DATE');
")

if [ -z "$AVAILABLE" ] || [ "$AVAILABLE" -le 0 ]; then
    echo -e "\nNo available rooms for model ID $MODEL_ID from $START_DATE to $END_DATE"
    exit 1
fi

mariadb hotel -e "
    INSERT INTO reservations (customer_id, model_id, start_date, end_date)
    VALUES ($CUSTOMER_ID, $MODEL_ID, '$START_DATE', '$END_DATE');
"

echo -e "\nReservation created successfully for customer ID $CUSTOMER_ID from $START_DATE to $END_DATE for model ID $MODEL_ID"
