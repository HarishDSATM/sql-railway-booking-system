
-- Railway Booking System – SQL Script

-- 1. Create Database
CREATE DATABASE IF NOT EXISTS railway_booking_system;
USE railway_booking_system;

-- 2. Tables

-- Users table: stores login users who book tickets
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Stations table
CREATE TABLE IF NOT EXISTS stations (
    station_id INT AUTO_INCREMENT PRIMARY KEY,
    station_name VARCHAR(100) NOT NULL,
    station_code VARCHAR(10) NOT NULL UNIQUE,
    city VARCHAR(100)
);

-- Trains table
CREATE TABLE IF NOT EXISTS trains (
    train_id INT AUTO_INCREMENT PRIMARY KEY,
    train_name VARCHAR(100) NOT NULL,
    train_number VARCHAR(20) NOT NULL UNIQUE,
    total_seats INT NOT NULL
);

-- Routes table: which train goes between which stations
CREATE TABLE IF NOT EXISTS routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    train_id INT NOT NULL,
    source_station_id INT NOT NULL,
    destination_station_id INT NOT NULL,
    departure_time TIME NOT NULL,
    arrival_time TIME NOT NULL,
    FOREIGN KEY (train_id) REFERENCES trains(train_id),
    FOREIGN KEY (source_station_id) REFERENCES stations(station_id),
    FOREIGN KEY (destination_station_id) REFERENCES stations(station_id)
);

-- Bookings table
CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    route_id INT NOT NULL,
    travel_date DATE NOT NULL,
    seats_booked INT NOT NULL,
    booking_status VARCHAR(20) DEFAULT 'CONFIRMED',
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (route_id) REFERENCES routes(route_id)
);

-- Payments table
CREATE TABLE IF NOT EXISTS payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    booking_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    payment_mode VARCHAR(20) NOT NULL,
    payment_status VARCHAR(20) DEFAULT 'SUCCESS',
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

-- 3. Sample Data

INSERT INTO users (full_name, email, phone) VALUES
('Harish Potadar', 'harish@example.com', '9876543210'),
('Ravi Kumar', 'ravi@example.com', '9876500000');

INSERT INTO stations (station_name, station_code, city) VALUES
('Bengaluru City Junction', 'SBC', 'Bengaluru'),
('Chennai Central', 'MAS', 'Chennai'),
('Mumbai Central', 'MMCT', 'Mumbai'),
('Delhi Junction', 'DLI', 'Delhi');

INSERT INTO trains (train_name, train_number, total_seats) VALUES
('Udaya Express', '16529', 800),
('Chennai Express', '12609', 900);

INSERT INTO routes (train_id, source_station_id, destination_station_id, departure_time, arrival_time) VALUES
(1, 1, 2, '06:30:00', '14:30:00'),
(2, 2, 3, '15:00:00', '07:00:00'),
(2, 3, 4, '09:00:00', '21:00:00');

INSERT INTO bookings (user_id, route_id, travel_date, seats_booked, booking_status) VALUES
(1, 1, '2025-12-01', 2, 'CONFIRMED'),
(2, 2, '2025-12-05', 1, 'CONFIRMED');

INSERT INTO payments (booking_id, amount, payment_mode, payment_status) VALUES
(1, 1500.00, 'UPI', 'SUCCESS'),
(2, 850.00, 'CARD', 'SUCCESS');

-- 4. Sample Queries (CRUD + Reports)

-- a) Get all trains
SELECT * FROM trains;

-- b) Find all routes for a given source and destination
SELECT r.route_id, t.train_name, s1.station_name AS source, s2.station_name AS destination,
       r.departure_time, r.arrival_time
FROM routes r
JOIN trains t ON r.train_id = t.train_id
JOIN stations s1 ON r.source_station_id = s1.station_id
JOIN stations s2 ON r.destination_station_id = s2.station_id
WHERE s1.station_code = 'SBC' AND s2.station_code = 'MAS';

-- c) Check seat availability for a specific route and date
SELECT 
    r.route_id,
    t.train_name,
    t.total_seats - IFNULL(SUM(b.seats_booked), 0) AS available_seats
FROM routes r
JOIN trains t ON r.train_id = t.train_id
LEFT JOIN bookings b ON r.route_id = b.route_id AND b.travel_date = '2025-12-01'
WHERE r.route_id = 1
GROUP BY r.route_id, t.train_name, t.total_seats;

-- d) View all bookings of a particular user
SELECT b.booking_id, t.train_name, b.travel_date, b.seats_booked, b.booking_status
FROM bookings b
JOIN routes r ON b.route_id = r.route_id
JOIN trains t ON r.train_id = t.train_id
WHERE b.user_id = 1;

-- e) Update booking status (example of UPDATE)
UPDATE bookings
SET booking_status = 'CANCELLED'
WHERE booking_id = 2;

-- f) Delete a cancelled booking (example of DELETE)
DELETE FROM bookings
WHERE booking_id = 2 AND booking_status = 'CANCELLED';

-- g) Total revenue generated
SELECT SUM(amount) AS total_revenue
FROM payments
WHERE payment_status = 'SUCCESS';

-- h) Daily bookings report
SELECT travel_date, COUNT(*) AS total_bookings, SUM(seats_booked) AS total_seats_booked
FROM bookings
GROUP BY travel_date
ORDER BY travel_date DESC;
