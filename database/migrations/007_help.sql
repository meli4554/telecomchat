CREATE TABLE help_requests (
  id CHAR(36) PRIMARY KEY,
  user_id CHAR(36) NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT NOT NULL,
  category ENUM('fibra','cabeamento','gpon','rf','wireless','cftv','telefonia','datacenter','torres','outro') NOT NULL,
  urgency ENUM('baixa','media','alta','critica') DEFAULT 'media',
  status ENUM('aberto','em_andamento','resolvido') DEFAULT 'aberto',
  media_keys JSON DEFAULT NULL,
  response_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_help_user (user_id),
  INDEX idx_help_status (status),
  INDEX idx_help_category (category),
  INDEX idx_help_created (created_at DESC),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE help_responses (
  id CHAR(36) PRIMARY KEY,
  help_request_id CHAR(36) NOT NULL,
  user_id CHAR(36) NOT NULL,
  text_content TEXT NOT NULL,
  is_accepted BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_helpres_request (help_request_id),
  INDEX idx_helpres_user (user_id),
  FOREIGN KEY (help_request_id) REFERENCES help_requests(id) ON DELETE CASCADE,
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
