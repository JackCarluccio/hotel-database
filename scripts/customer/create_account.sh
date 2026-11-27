#!/usr/bin/env bash

NAME="$1"
PHONE="$2"
EMAIL="$3"

echo -e "\nCreating account for $NAME with phone number $PHONE and email $EMAIL"

mariadb -e "
    USE hotel;

    INSERT INTO customers (name, phone, email)
    VALUES ('$NAME', '$PHONE', '$EMAIL');
"
