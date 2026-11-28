#!/usr/bin/env bash

RESERVATION_ID="$1"

if [ -z "$RESERVATION_ID" ]; then
    echo -e "Usage: $0 <reservation_id>"
    exit 1
fi

# Make sure no booking with this reservation ID exists
BOOKING_EXISTS=$(mariadb hotel -N -B -e "
    SELECT COUNT(*)
    FROM bookings
    WHERE reservation_id = $RESERVATION_ID;
")

if [ "$BOOKING_EXISTS" -gt 0 ]; then
    echo -e "Cannot check in. A booking with reservation ID $RESERVATION_ID already exists."
    exit 1
fi

# Find an available room for this reservation
ROOM_NUMBER=$(mariadb hotel -N -B -e "
    SELECT room_number
    FROM rooms
    WHERE model_id = (
        SELECT model_id
        FROM reservations
        WHERE reservation_id = $RESERVATION_ID
    )
    AND occupied_reservation_id IS NULL
    LIMIT 1;
")

if [ -z "$ROOM_NUMBER" ]; then
    echo -e "No available rooms for reservation ID $RESERVATION_ID."
    exit 1
fi

# Create a booking for this reservation
mariadb hotel -e "
    INSERT INTO bookings (reservation_id, room_number)
    VALUES ($RESERVATION_ID, $ROOM_NUMBER);
"

# Update the room to mark it as occupied
mariadb hotel -e "
    UPDATE rooms
    SET occupied_reservation_id = $RESERVATION_ID
    WHERE room_number = $ROOM_NUMBER;
"

echo -e "\nCheck-in successful for reservation ID $RESERVATION_ID. Room number assigned: $ROOM_NUMBER"
