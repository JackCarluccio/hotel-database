#!/usr/bin/env bash

NAME="$1"
PHONE="$2"
EMAIL="$3"

if [ -z "$NAME" ] || [ -z "$PHONE" ] || [ -z "$EMAIL" ]; then
    echo -e "Usage: $0 <name> <phone> <email>"
    exit 1
fi

echo -e "Creating account for $NAME with phone number $PHONE and email $EMAIL"

OUTPUT=$(mariadb hotel -N -B -e "
    INSERT INTO customers (name, phone, email)
    VALUES ('$NAME', '$PHONE', '$EMAIL');

    SELECT LAST_INSERT_ID();
" 2>&1)

if [ $? -eq 0 ]; then
    echo "Account created successfully. Your customer ID is: $OUTPUT"
    exit 0
else
    echo -e "Error creating account:\n$OUTPUT"
    exit 1
fi
