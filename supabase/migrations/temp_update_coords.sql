UPDATE warehouses SET latitude = 40.4168, longitude = -3.7038 WHERE name = 'Main Warehouse';
UPDATE warehouses SET latitude = 41.3851, longitude = 2.1734 WHERE name = 'East Distribution';
UPDATE warehouses SET latitude = 39.4699, longitude = -0.3763 WHERE name = 'West Hub';
UPDATE warehouses SET latitude = 37.3891, longitude = -5.9845 WHERE name = 'Southern Distribution';
UPDATE warehouses SET latitude = 43.2630, longitude = -2.9350 WHERE name = 'Northern Hub';
UPDATE shipments SET destination_lat = 40.4168, destination_lng = -3.7038 WHERE destination_lat IS NULL OR destination_lng IS NULL;
