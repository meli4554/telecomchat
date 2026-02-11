CREATE TABLE posts (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  text_content TEXT DEFAULT NULL,
  media_type ENUM('none','image','video') DEFAULT 'none',
  media_keys JSON DEFAULT NULL,
  like_count INT DEFAULT 0,
  comment_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_posts_user (user_id),
  INDEX idx_posts_created (created_at DESC),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
