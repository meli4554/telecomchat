CREATE TABLE chat_messages (
  id CHAR(36) PRIMARY KEY,
  city_normalized VARCHAR(100) NOT NULL,
  user_id CHAR(36) NOT NULL,
  text_content TEXT DEFAULT NULL,
  media_key VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_chat_city (city_normalized),
  INDEX idx_chat_created (created_at DESC),
  INDEX idx_chat_city_created (city_normalized, created_at DESC),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
