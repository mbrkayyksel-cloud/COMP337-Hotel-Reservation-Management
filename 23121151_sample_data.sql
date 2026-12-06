-- COMP337 Term Project Part 1 - Hotel Reception Management
-- Sample data. Run AFTER 01_create_schema.sql
-- All personal data below is fictional.

USE hotel_reception;

-- ---------------------------------------------------------
-- room_types (4)
-- ---------------------------------------------------------
INSERT INTO room_types (type_id, type_name, capacity, price_per_night, description) VALUES
(1, 'Single', 1, 1200.00, 'Single bed, city view'),
(2, 'Double', 2, 1800.00, 'Double bed, balcony'),
(3, 'Family', 4, 2600.00, 'Two bedrooms, up to 4 guests'),
(4, 'Suite',  3, 4200.00, 'Living room, sea view, jacuzzi');

-- ---------------------------------------------------------
-- rooms (14)
-- ---------------------------------------------------------
INSERT INTO rooms (room_id, room_number, floor_no, type_id, status) VALUES
(1,  '101', 1, 1, 'available'),
(2,  '102', 1, 1, 'occupied'),
(3,  '103', 1, 2, 'available'),
(4,  '104', 1, 2, 'occupied'),
(5,  '105', 1, 2, 'available'),
(6,  '201', 2, 2, 'available'),
(7,  '202', 2, 2, 'available'),
(8,  '203', 2, 3, 'available'),
(9,  '204', 2, 3, 'available'),
(10, '205', 2, 4, 'occupied'),
(11, '301', 3, 4, 'available'),
(12, '302', 3, 4, 'available'),
(13, '303', 3, 3, 'available'),
(14, '304', 3, 2, 'maintenance');

-- ---------------------------------------------------------
-- staff (4)
-- ---------------------------------------------------------
INSERT INTO staff (staff_id, full_name, role, username, hire_date) VALUES
(1, 'Ayşe Yılmaz',  'receptionist', 'ayse.y',   '2022-03-15'),
(2, 'Mehmet Demir', 'receptionist', 'mehmet.d', '2023-06-01'),
(3, 'Zeynep Kaya',  'manager',      'zeynep.k', '2019-09-10'),
(4, 'Hasan Güneş',  'housekeeping', 'hasan.g',  '2024-01-20');

-- ---------------------------------------------------------
-- guests (12)
-- ---------------------------------------------------------
INSERT INTO guests (guest_id, first_name, last_name, phone, email, id_number) VALUES
(1,  'Ali',    'Korkmaz', '+90 532 111 2233', 'ali.korkmaz@example.com',  '10000000001'),
(2,  'Elif',   'Şahin',   '+90 533 222 3344', 'elif.sahin@example.com',   '10000000002'),
(3,  'Can',    'Öztürk',  '+90 534 333 4455', 'can.ozturk@example.com',   '10000000003'),
(4,  'Selin',  'Arslan',  '+90 535 444 5566', 'selin.arslan@example.com', '10000000004'),
(5,  'Burak',  'Çelik',   '+90 536 555 6677', 'burak.celik@example.com',  '10000000005'),
(6,  'Deniz',  'Aydın',   '+90 537 666 7788', 'deniz.aydin@example.com',  '10000000006'),
(7,  'Merve',  'Yıldız',  '+90 538 777 8899', 'merve.yildiz@example.com', '10000000007'),
(8,  'Emre',   'Polat',   '+90 539 888 9900', 'emre.polat@example.com',   '10000000008'),
(9,  'Zeynep', 'Aksoy',   '+90 541 999 0011', 'zeynep.aksoy@example.com', '10000000009'),
(10, 'Mert',   'Kaplan',  '+90 542 000 1122', 'mert.kaplan@example.com',  '10000000010'),
(11, 'John',   'Smith',   '+44 7700 900123',  'john.smith@example.com',   'P1234567'),
(12, 'Anna',   'Müller',  '+49 151 2345678',  'anna.mueller@example.com', 'P7654321');

-- ---------------------------------------------------------
-- services (6)
-- ---------------------------------------------------------
INSERT INTO services (service_id, service_name, price) VALUES
(1, 'Breakfast',        250.00),
(2, 'Laundry',          150.00),
(3, 'Airport Transfer', 800.00),
(4, 'Spa',              900.00),
(5, 'Minibar',          200.00),
(6, 'Extra Bed',        400.00);

-- ---------------------------------------------------------
-- reservations (14) - mixed statuses
-- ---------------------------------------------------------
INSERT INTO reservations
(reservation_id, guest_id, room_id, staff_id, check_in_date, check_out_date, num_guests, status) VALUES
(1,  1,  1,  1, '2026-11-20', '2026-11-23', 1, 'checked_out'),
(2,  2,  3,  2, '2026-11-22', '2026-11-25', 2, 'checked_out'),
(3,  3,  8,  1, '2026-11-28', '2026-12-01', 4, 'checked_out'),
(4,  4,  10, 2, '2026-12-01', '2026-12-06', 2, 'checked_in'),
(5,  5,  4,  1, '2026-12-03', '2026-12-07', 2, 'checked_in'),
(6,  6,  2,  2, '2026-12-04', '2026-12-06', 1, 'checked_in'),
(7,  7,  6,  1, '2026-12-06', '2026-12-09', 2, 'booked'),
(8,  8,  11, 2, '2026-12-08', '2026-12-12', 2, 'booked'),
(9,  9,  9,  1, '2026-12-10', '2026-12-14', 3, 'booked'),
(10, 10, 5,  2, '2026-12-12', '2026-12-15', 2, 'booked'),
(11, 11, 12, 1, '2026-12-15', '2026-12-20', 2, 'booked'),
(12, 12, 7,  2, '2026-12-05', '2026-12-08', 2, 'cancelled'),
(13, 1,  3,  1, '2026-12-20', '2026-12-23', 2, 'booked'),
(14, 3,  8,  2, '2026-12-24', '2026-12-28', 4, 'booked');

-- ---------------------------------------------------------
-- payments (12)
-- ---------------------------------------------------------
INSERT INTO payments (payment_id, reservation_id, amount, payment_method, payment_date) VALUES
(1,  1,  3600.00, 'cash',          '2026-11-23 11:05:00'),
(2,  2,  2000.00, 'credit_card',   '2026-11-22 14:20:00'),
(3,  2,  3400.00, 'credit_card',   '2026-11-25 10:45:00'),
(4,  3,  7800.00, 'credit_card',   '2026-12-01 11:30:00'),
(5,  3,   600.00, 'cash',          '2026-12-01 11:35:00'),
(6,  4,  5000.00, 'credit_card',   '2026-12-01 15:10:00'),
(7,  5,  3000.00, 'bank_transfer', '2026-12-03 13:00:00'),
(8,  6,  2400.00, 'debit_card',    '2026-12-04 16:40:00'),
(9,  7,  1800.00, 'credit_card',   '2026-12-01 09:15:00'),
(10, 8,  4000.00, 'bank_transfer', '2026-12-02 12:00:00'),
(11, 9,  3000.00, 'credit_card',   '2026-12-03 17:25:00'),
(12, 11, 5000.00, 'credit_card',   '2026-12-04 10:10:00');

-- ---------------------------------------------------------
-- reservation_services (15)
-- ---------------------------------------------------------
INSERT INTO reservation_services (reservation_id, service_id, quantity) VALUES
(1, 1, 3),
(1, 2, 1),
(2, 1, 6),
(2, 3, 1),
(3, 1, 12),
(3, 6, 1),
(4, 1, 10),
(4, 4, 2),
(4, 5, 3),
(5, 1, 8),
(5, 3, 1),
(6, 2, 2),
(7, 3, 1),
(8, 1, 8),
(9, 6, 1);

-- ---------------------------------------------------------
-- Quick check: row counts of every table
-- ---------------------------------------------------------
SELECT 'room_types' AS tbl, COUNT(*) AS cnt FROM room_types
UNION ALL SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL SELECT 'staff', COUNT(*) FROM staff
UNION ALL SELECT 'guests', COUNT(*) FROM guests
UNION ALL SELECT 'services', COUNT(*) FROM services
UNION ALL SELECT 'reservations', COUNT(*) FROM reservations
UNION ALL SELECT 'payments', COUNT(*) FROM payments
UNION ALL SELECT 'reservation_services', COUNT(*) FROM reservation_services;