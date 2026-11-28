#!/usr/bin/env bash

START_DATE="$1"
END_DATE="$2"

if [ -z "$START_DATE" ] || [ -z "$END_DATE" ]; then
    echo -e "Usage: $0 <start_date> <end_date> [feature1] [feature2] ..."
    exit 1
fi

shift 2
FEATURE_COUNT=$#

# Define the WHERE clause for filtering models based on features
if [ "$FEATURE_COUNT" -eq 0 ]; then
    FEATURE_FILTER="TRUE"
else
    # Format arguments like sql 'Feature 1','Feature 2'
    FEATURE_LIST=$(printf "'%s'," "$@")
    FEATURE_LIST="${FEATURE_LIST%,}"

    FEATURE_FILTER="(
        SELECT COUNT(*)
        FROM model_features
        JOIN features ON model_features.feature_id = features.feature_id
        WHERE model_features.model_id = models.model_id
          AND features.name IN ($FEATURE_LIST)
    ) = $FEATURE_COUNT"
fi

echo -e "\nSearching for available room models from $START_DATE to $END_DATE with features: $*"

mariadb -e "
    USE hotel;

    SELECT
        models.model_id AS 'Model ID',
        models.type AS 'Room Type',
        models.beds AS 'Number of Beds',
        (
            (
                SELECT COUNT(*)
                FROM rooms
                WHERE rooms.model_id = models.model_id
            )
            -
            (
                SELECT COUNT(*)
                FROM reservations
                WHERE reservations.model_id = models.model_id
                    AND reservations.start_date <= '$END_DATE'
                    AND reservations.end_date >= '$START_DATE'
            )
        ) AS 'Available Rooms'
    FROM models
    WHERE $FEATURE_FILTER
    HAVING \`Available Rooms\` > 0;
"
