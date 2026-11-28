#!/usr/bin/env bash

ROOM_NUMBER="$1"

if [ -z "$ROOM_NUMBER" ]; then
    echo -e "Usage: $0 <room_number>"
    exit 1
fi

# Make sure the room is currently occupied
OCCUPIED=$(mariadb hotel -N -B -e "
    SELECT occupied_reservation_id
    FROM rooms
    WHERE room_number = $ROOM_NUMBER;
")

if [ -z "$OCCUPIED" ] || [ "$OCCUPIED" = "NULL" ]; then
    echo -e "Room $ROOM_NUMBER is not currently occupied."
    exit 1
fi

# Set the room to be unoccupied
mariadb hotel -e "
    UPDATE rooms
    SET occupied_reservation_id = NULL
    WHERE room_number = $ROOM_NUMBER;
"

echo "Check-out successful for room number $ROOM_NUMBER."
