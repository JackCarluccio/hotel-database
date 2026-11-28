#!/usr/bin/env bash

echo "Showing all models and their features:"

mariadb hotel -e "
    SELECT
        models.model_id AS 'Model ID',
        models.type AS 'Model Type',
        models.beds AS 'Number of Beds',
        GROUP_CONCAT(features.name SEPARATOR ', ') AS 'Features'
    FROM models
        LEFT JOIN model_features ON models.model_id = model_features.model_id
        LEFT JOIN features ON model_features.feature_id = features.feature_id
    GROUP BY models.model_id;
"
