-- =========================================================
-- Workplace Skills for Engineers - Final Group Project
-- Example MySQL Schema + Startup Data (InfinityFree compatible)
-- =========================================================
-- Recommended charset/collation (optional)
-- CREATE DATABASE portal_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
-- USE portal_db;

-- Drop tables in dependency order
DROP TABLE IF EXISTS request_comments;
DROP TABLE IF EXISTS service_requests;
DROP TABLE IF EXISTS users;

-- ---------------------------------------------------------
-- USERS (simple accounts for admin/student/staff)
-- NOTE: For a 2-day project, teams may also choose to skip
-- login and just store "submitted_by_name/email" on requests.
-- ---------------------------------------------------------
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(120) NOT NULL UNIQUE,
  role ENUM('user','admin') NOT NULL DEFAULT 'user',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- SERVICE REQUESTS (core entity)
-- Example use cases: help requests, bookings, registrations,
-- lost & found reports, etc.
-- ---------------------------------------------------------
CREATE TABLE service_requests (
  request_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(120) NOT NULL,
  description TEXT NOT NULL,
  category VARCHAR(60) NOT NULL,
  status ENUM('new','in_progress','resolved','rejected') NOT NULL DEFAULT 'new',
  priority ENUM('low','medium','high') NOT NULL DEFAULT 'medium',
  submitted_by_user_id INT,
  submitted_by_name VARCHAR(120),
  submitted_by_email VARCHAR(120),
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_requests_user
    FOREIGN KEY (submitted_by_user_id) REFERENCES users(user_id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- REQUEST COMMENTS (optional but good for "admin notes")
-- ---------------------------------------------------------
CREATE TABLE request_comments (
  comment_id INT AUTO_INCREMENT PRIMARY KEY,
  request_id INT NOT NULL,
  commenter_user_id INT,
  comment_text TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_comments_request
    FOREIGN KEY (request_id) REFERENCES service_requests(request_id)
    ON DELETE CASCADE,
  CONSTRAINT fk_comments_user
    FOREIGN KEY (commenter_user_id) REFERENCES users(user_id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

-- ---------------------------------------------------------
-- Seed Data (safe for demos)
-- ---------------------------------------------------------
INSERT INTO users (full_name, email, role) VALUES
('Alex Doe', 'alex@costaatt.edu.tt', 'admin'),
('Sam Lee', 'sam@costaatt.edu.tt', 'user'),
('Jordan Singh', 'jordan@costaatt.edu.tt', 'user');

INSERT INTO service_requests
(title, description, category, status, priority, submitted_by_user_id)
VALUES
('Password reset assistance',
 'Cannot access account after password change. Need reset instructions.',
 'IT Support', 'new', 'high', 2),
('Request lab booking',
 'Booking request for Lab 3 on Friday 2–4pm for group meeting.',
 'Bookings', 'in_progress', 'medium', 3),
('Update event information',
 'Event poster details changed. Please update the event page.',
 'Web Content', 'resolved', 'low', 2);

INSERT INTO request_comments (request_id, commenter_user_id, comment_text) VALUES
(2, 1, 'Checking room availability and timetable.'),
(3, 1, 'Updated the event details and re-published.');
