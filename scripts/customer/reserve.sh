#!/usr/bin/env bash

CUSTOMER_ID="$1"
START_DATE="$2"
END_DATE="$3"
MODEL_ID="$4"

if [ -z "$CUSTOMER_ID" ] || [ -z "$START_DATE" ] || [ -z "$END_DATE" ] || [ -z "$MODEL_ID" ]; then
    echo -e "Usage: $0 <customer_id> <start_date> <end_date> <model_id> [special_request1] [special_request2] ..."
    exit 1
fi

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

OUTPUT=$(mariadb hotel -e "
    INSERT INTO reservations (customer_id, model_id, start_date, end_date)
    VALUES ($CUSTOMER_ID, $MODEL_ID, '$START_DATE', '$END_DATE');

    SELECT LAST_INSERT_ID();
")

RESERVATION_ID=$(echo "$OUTPUT" | tail -1)

shift 4
SPECIAL_REQUESTS=$#

if [ "$SPECIAL_REQUESTS" -gt 0 ]; then
    for REQUEST in "$@"; do
        mariadb hotel -e "
            INSERT INTO special_requests (request, reservation_id)
            VALUES ('$REQUEST', $RESERVATION_ID);
        "
    done
fi

echo -e "\nReservation created successfully for customer ID $CUSTOMER_ID from $START_DATE to $END_DATE for model ID $MODEL_ID"
