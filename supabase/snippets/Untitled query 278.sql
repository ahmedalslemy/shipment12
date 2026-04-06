UPDATE warehouses SET latitude = 40.4168, longitude = -3.7038 WHERE name = 'Main Warehouse';
UPDATE warehouses SET latitude = 41.3851, longitude = 2.1734 WHERE name = 'East Distribution';
UPDATE warehouses SET latitude = 39.4699, longitude = -0.3763 WHERE name = 'West Hub';

UPDATE shipments SET destination_lat = 41.3851, destination_lng = 2.1734 WHERE id = 'ada7c768-af85-4333-b1c6-58ab4f8677c7';
UPDATE shipments SET destination_lat = 39.4699, destination_lng = -0.3763 WHERE id = '0b7a1535-27f2-4351-8462-7d901f1cc095';
UPDATE shipments SET destination_lat = 43.2630, destination_lng = -2.9350 WHERE id = 'e5555555-5555-5555-5555-555555555555';
UPDATE shipments SET destination_lat = 36.7213, destination_lng = -4.3824 WHERE id = 'e6666666-6666-6666-6666-666666666666';