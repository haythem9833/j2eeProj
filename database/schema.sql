-- Grand Horizon Hotel — initialize MySQL database
CREATE DATABASE IF NOT EXISTS grand_horizon_hotel CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE grand_horizon_hotel;

DROP TABLE IF EXISTS reservations;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  email VARCHAR(190) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  first_name VARCHAR(100) NOT NULL,
  last_name VARCHAR(100) NOT NULL,
  phone VARCHAR(50),
  role ENUM('CLIENT','ADMIN') NOT NULL DEFAULT 'CLIENT',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE rooms (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  category VARCHAR(120) NOT NULL,
  description TEXT,
  price_per_night DECIMAL(10,2) NOT NULL,
  badge VARCHAR(80),
  image_url VARCHAR(500)
);

CREATE TABLE reservations (
  id BIGINT AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT NOT NULL,
  room_id BIGINT NOT NULL,
  check_in DATE NOT NULL,
  check_out DATE NOT NULL,
  guest_count INT NOT NULL DEFAULT 1,
  special_requests TEXT,
  status VARCHAR(40) NOT NULL DEFAULT 'PENDING',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_res_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_res_room FOREIGN KEY (room_id) REFERENCES rooms(id)
);

INSERT INTO users (email, password, first_name, last_name, phone, role) VALUES
('admin@grandhorizon.com', 'admin123', 'Grace', 'Admin', '+1 (800) 555-HORIZON', 'ADMIN'),
('client@grandhorizon.com', 'client123', 'John', 'Doe', '+1 (555) 000-0000', 'CLIENT');

INSERT INTO rooms (name, category, description, price_per_night, badge, image_url) VALUES
('Azure Deluxe Suite', 'Deluxe Suite',
 'A spacious 55m² retreat with panoramic ocean views, king-size bed, and a private balcony for unforgettable sunsets.',
 320.00, 'Popular', 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=600&q=80'),
('Coral Ocean Room', 'Ocean View',
 'Wake up to the sound of waves in this beautifully appointed 42m² room featuring floor-to-ceiling windows.',
 220.00, 'Best Value', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=600&q=80'),
('The Grand Presidential', 'Presidential Suite',
 'The pinnacle of luxury — 120m² of pure elegance with a private lounge, butler service, and wraparound terrace.',
 850.00, 'Premium', 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=600&q=80'),
('Family Garden Room', 'Family Room',
 'Comfortable suites with garden outlooks, ideal for families seeking space and tranquility.',
 280.00, 'Family', 'https://images.unsplash.com/photo-1596394516093-501dd68fb342?w=600&q=80');
