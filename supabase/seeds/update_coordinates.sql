-- Update warehouses with coordinates
UPDATE warehouses SET latitude = 40.4168, longitude = -3.7038 WHERE name = 'Main Warehouse';
UPDATE warehouses SET latitude = 41.3851, longitude = 2.1734 WHERE name = 'East Distribution';
UPDATE warehouses SET latitude = 39.4699, longitude = -0.3763 WHERE name = 'West Hub';
UPDATE warehouses SET latitude = 37.3891, longitude = -5.9845 WHERE name = 'Southern Distribution';
UPDATE warehouses SET latitude = 43.2630, longitude = -2.9350 WHERE name = 'Northern Hub';

-- Update shipments with varied destination coordinates
UPDATE shipments SET destination_lat = 40.4168, destination_lng = -3.7038 WHERE id = '75bb215b-e2e9-49b5-8b1d-430001e32d16';
UPDATE shipments SET destination_lat = 41.3851, destination_lng = 2.1734 WHERE id = 'ada7c768-af85-4333-b1c6-58ab4f8677c7';
UPDATE shipments SET destination_lat = 39.4699, destination_lng = -0.3763 WHERE id = '0b7a1535-27f2-4351-8462-7d901f1cc095';
UPDATE shipments SET destination_lat = 37.3891, destination_lng = -5.9845 WHERE id = 'e4444444-4444-4444-4444-444444444444';
UPDATE shipments SET destination_lat = 43.2630, destination_lng = -2.9350 WHERE id = 'e5555555-5555-5555-5555-555555555555';
UPDATE shipments SET destination_lat = 36.7213, destination_lng = -4.3824 WHERE id = 'e6666666-6666-6666-6666-666666666666';
