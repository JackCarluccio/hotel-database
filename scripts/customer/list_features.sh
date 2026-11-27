#!/usr/bin/env bash

MODEL_ID="$1"

echo -e "\nListing features for model ID: $MODEL_ID"

mariadb -e "
    USE hotel;

    SELECT
        features.name AS 'Name',
        features.description AS 'Description'
    FROM features
        JOIN model_features ON features.feature_id = model_features.feature_id
    WHERE model_features.model_id = $MODEL_ID;
"
