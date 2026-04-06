-- Add coordinate columns to warehouses and shipments tables
-- This migration adds latitude/longitude fields for map integration

-- Add columns to warehouses table
ALTER TABLE warehouses ADD COLUMN IF NOT EXISTS latitude DOUBLE PRECISION;
ALTER TABLE warehouses ADD COLUMN IF NOT EXISTS longitude DOUBLE PRECISION;

-- Add columns to shipments table  
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS destination_lat DOUBLE PRECISION;
ALTER TABLE shipments ADD COLUMN IF NOT EXISTS destination_lng DOUBLE PRECISION;

-- Update existing warehouse data with coordinates
UPDATE warehouses SET latitude = 40.4168, longitude = -3.7038 WHERE name ILIKE '%madrid%' OR id = 'c1111111-1111-1111-1111-111111111111';
UPDATE warehouses SET latitude = 41.3851, longitude = 2.1734 WHERE name ILIKE '%barcelona%' OR id = 'c2222222-2222-2222-2222-222222222222';
UPDATE warehouses SET latitude = 39.4699, longitude = -0.3763 WHERE name ILIKE '%valencia%' OR id = 'c3333333-3333-3333-3333-333333333333';
UPDATE warehouses SET latitude = 37.3891, longitude = -5.9845 WHERE name ILIKE '%seville%' OR id = 'c4444444-4444-4444-4444-444444444444';
UPDATE warehouses SET latitude = 43.2630, longitude = -2.9350 WHERE name ILIKE '%bilbao%' OR id = 'c5555555-5555-5555-5555-555555555555';

-- Update existing shipment data with sample destination coordinates
-- These are realistic delivery locations across Spain
UPDATE shipments SET destination_lat = 40.4168, destination_lng = -3.7038 WHERE destination_address ILIKE '%madrid%';
UPDATE shipments SET destination_lat = 41.3851, destination_lng = 2.1734 WHERE destination_address ILIKE '%barcelona%';
UPDATE shipments SET destination_lat = 39.4699, destination_lng = -0.3763 WHERE destination_address ILIKE '%valencia%';
UPDATE shipments SET destination_lat = 37.3891, destination_lng = -5.9845 WHERE destination_address ILIKE '%seville%';
UPDATE shipments SET destination_lat = 43.2630, destination_lng = -2.9350 WHERE destination_address ILIKE '%bilbao%';
UPDATE shipments SET destination_lat = 28.4682, destination_lng = -16.3556 WHERE destination_address ILIKE '%tenerife%' OR destination_address ILIKE '%canarias%';
UPDATE shipments SET destination_lat = 36.7213, destination_lng = -4.3824 WHERE destination_address ILIKE '%malaga%';
UPDATE shipments SET destination_lat = 39.9926, destination_lng = -0.0516 WHERE destination_address ILIKE '%castellon%' OR destination_address ILIKE '%castelló%';

-- Set default coordinates for shipments without location data
UPDATE shipments SET destination_lat = 40.4168, destination_lng = -3.7038 WHERE destination_lat IS NULL OR destination_lng IS NULL;
