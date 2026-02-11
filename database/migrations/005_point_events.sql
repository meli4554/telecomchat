CREATE TABLE point_events (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  event_type ENUM('post','like_received','comment','help_response','help_accepted') NOT NULL,
  points INT NOT NULL,
  reference_id CHAR(36) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_points_user (user_id),
  INDEX idx_points_created (created_at DESC),
  INDEX idx_points_type (event_type),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
