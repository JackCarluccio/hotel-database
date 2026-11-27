#!/usr/bin/env bash

mariadb <<EOF

DROP DATABASE IF EXISTS hotel;
CREATE DATABASE hotel;
USE hotel;

EOF

./scripts/setup/tables.sh
./scripts/setup/populate.sh
