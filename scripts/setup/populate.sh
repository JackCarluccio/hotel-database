#!/usr/bin/env bash

mariadb <<EOF

USE hotel;

INSERT INTO features (name, description) VALUES
    ('Wi-Fi', 'High-speed wireless internet access'),
    ('Air Conditioning', 'Climate control for comfort'),
    ('Mini Bar', 'A small refrigerator stocked with beverages and snacks'),
    ('Room Service', 'In-room dining service available 24/7'),
    ('Flat Screen TV', 'Television with cable and streaming options'),
    ('Safe', 'Secure storage for valuables'),
    ('Balcony', 'Private outdoor space with seating'),
    ('Jacuzzi', 'Hot tub for relaxation');

INSERT INTO models (type, beds) VALUES
    ('Standard', 1),
    ('Standard', 2),
    ('Deluxe', 1),
    ('Deluxe', 2),
    ('Suite', 1),
    ('Suite', 2),
    ('Penthouse', 3),
    ('Penthouse', 4);

INSERT INTO model_features (model_id, feature_id) VALUES
    (1, 1), (1, 2), (1, 5), (1, 6),
    (2, 1), (2, 2), (2, 5), (2, 6),
    (3, 1), (3, 2), (3, 3), (3, 4), (3, 5), (3, 6),
    (4, 1), (4, 2), (4, 3), (4, 4), (4, 5), (4, 6),
    (5, 1), (5, 2), (5, 3), (5, 4), (5, 5), (5, 6),
    (6, 1), (6, 2), (6, 3), (6, 4), (6, 5), (6, 6),
    (7, 1), (7, 2), (7, 3), (7, 4), (7, 5), (7, 6), (7, 7), (7, 8),
    (8, 1), (8, 2), (8, 3), (8, 4), (8, 5), (8, 6), (8, 7), (8, 8);

INSERT INTO rooms (room_number, model_id) VALUES
    (101, 1), (102, 1), (103, 2), (104, 2),
    (201, 3), (202, 3), (203, 4), (204, 4),
    (301, 5), (302, 5), (303, 6), (304, 6),
    (401, 7), (402, 7), (403, 8), (404, 8);

EOF
