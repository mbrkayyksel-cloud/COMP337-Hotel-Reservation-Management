-- COMP337 Term Project Part 1 - Hotel Reception Management
-- RDBMS: MySQL 8.0.16+ (CHECK constraints are enforced from this version)
-- Run: mysql -u root -p < 01_create_schema.sql

DROP DATABASE IF EXISTS hotel_reception;
CREATE DATABASE hotel_reception
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;
USE hotel_reception;

-- ---------------------------------------------------------
-- 1) guests
-- ---------------------------------------------------------
CREATE TABLE guests (
    guest_id    INT AUTO_INCREMENT PRIMARY KEY,
    first_name  VARCHAR(50)  NOT NULL,
    last_name   VARCHAR(50)  NOT NULL,
    phone       VARCHAR(20)  NOT NULL,
    email       VARCHAR(100) NOT NULL UNIQUE,
    id_number   VARCHAR(20)  NOT NULL UNIQUE,   -- national ID / passport no
    created_at  TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 2) room_types
-- ---------------------------------------------------------
CREATE TABLE room_types (
    type_id         INT AUTO_INCREMENT PRIMARY KEY,
    type_name       VARCHAR(30)   NOT NULL UNIQUE,
    capacity        INT           NOT NULL,
    price_per_night DECIMAL(10,2) NOT NULL,
    description     VARCHAR(200),
    CONSTRAINT chk_type_capacity CHECK (capacity > 0),
    CONSTRAINT chk_type_price    CHECK (price_per_night > 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 3) rooms
-- ---------------------------------------------------------
CREATE TABLE rooms (
    room_id     INT AUTO_INCREMENT PRIMARY KEY,
    room_number VARCHAR(10) NOT NULL UNIQUE,
    floor_no    INT         NOT NULL,
    type_id     INT         NOT NULL,
    status      ENUM('available','occupied','maintenance')
                NOT NULL DEFAULT 'available',
    CONSTRAINT chk_room_floor CHECK (floor_no >= 0),
    CONSTRAINT fk_rooms_type
        FOREIGN KEY (type_id) REFERENCES room_types(type_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 4) staff (reception employees)
-- ---------------------------------------------------------
CREATE TABLE staff (
    staff_id  INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role      ENUM('receptionist','manager','housekeeping')
              NOT NULL DEFAULT 'receptionist',
    username  VARCHAR(30)  NOT NULL UNIQUE,
    hire_date DATE         NOT NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 5) reservations
-- ---------------------------------------------------------
CREATE TABLE reservations (
    reservation_id  INT AUTO_INCREMENT PRIMARY KEY,
    guest_id        INT  NOT NULL,
    room_id         INT  NOT NULL,
    staff_id        INT  NOT NULL,
    check_in_date   DATE NOT NULL,
    check_out_date  DATE NOT NULL,
    num_guests      INT  NOT NULL DEFAULT 1,
    status          ENUM('booked','checked_in','checked_out','cancelled')
                    NOT NULL DEFAULT 'booked',
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_res_dates  CHECK (check_out_date > check_in_date),
    CONSTRAINT chk_res_guests CHECK (num_guests > 0),
    CONSTRAINT fk_res_guest
        FOREIGN KEY (guest_id) REFERENCES guests(guest_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_room
        FOREIGN KEY (room_id) REFERENCES rooms(room_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_res_staff
        FOREIGN KEY (staff_id) REFERENCES staff(staff_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_res_dates (check_in_date, check_out_date)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 6) payments
-- ---------------------------------------------------------
CREATE TABLE payments (
    payment_id     INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT           NOT NULL,
    amount         DECIMAL(10,2) NOT NULL,
    payment_method ENUM('cash','credit_card','debit_card','bank_transfer')
                   NOT NULL,
    payment_date   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_pay_amount CHECK (amount > 0),
    CONSTRAINT fk_pay_res
        FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 7) services (catalog of extra services)
-- ---------------------------------------------------------
CREATE TABLE services (
    service_id   INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(50)   NOT NULL UNIQUE,
    price        DECIMAL(10,2) NOT NULL,
    CONSTRAINT chk_service_price CHECK (price >= 0)
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- 8) reservation_services (N-N link: reservations <-> services)
-- ---------------------------------------------------------
CREATE TABLE reservation_services (
    reservation_id INT NOT NULL,
    service_id     INT NOT NULL,
    quantity       INT NOT NULL DEFAULT 1,
    added_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (reservation_id, service_id),
    CONSTRAINT chk_rs_quantity CHECK (quantity > 0),
    CONSTRAINT fk_rs_res
        FOREIGN KEY (reservation_id) REFERENCES reservations(reservation_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_rs_service
        FOREIGN KEY (service_id) REFERENCES services(service_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;