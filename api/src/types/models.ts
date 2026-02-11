export interface User {
  id: string;
  email: string;
  phone: string;
  password_hash: string;
  name: string;
  avatar_key: string | null;
  company: string | null;
  city: string;
  state: string;
  specialty: string;
  bio: string | null;
  is_premium: boolean;
  total_points: number;
  created_at: string;
  updated_at: string;
}

export interface UserPublic {
  id: string;
  name: string;
  avatar_key: string | null;
  company: string | null;
  city: string;
  state: string;
  specialty: string;
  bio: string | null;
  is_premium: boolean;
  total_points: number;
}

export interface Post {
  id: string;
  user_id: string;
  text_content: string | null;
  media_type: 'none' | 'image' | 'video';
  media_keys: string[] | null;
  like_count: number;
  comment_count: number;
  created_at: string;
  updated_at: string;
}

export interface Comment {
  id: string;
  post_id: string;
  user_id: string;
  text_content: string;
  created_at: string;
}

export interface Like {
  id: string;
  post_id: string;
  user_id: string;
  created_at: string;
}

export interface PointEvent {
  id: string;
  user_id: string;
  event_type: 'post' | 'like_received' | 'comment' | 'help_response' | 'help_accepted';
  points: number;
  reference_id: string | null;
  created_at: string;
}

export interface ChatMessage {
  id: string;
  city_normalized: string;
  user_id: string;
  text_content: string | null;
  media_key: string | null;
  created_at: string;
}

export interface HelpRequest {
  id: string;
  user_id: string;
  title: string;
  description: string;
  category: string;
  urgency: 'baixa' | 'media' | 'alta' | 'critica';
  status: 'aberto' | 'em_andamento' | 'resolvido';
  media_keys: string[] | null;
  response_count: number;
  created_at: string;
  updated_at: string;
}

export interface HelpResponse {
  id: string;
  help_request_id: string;
  user_id: string;
  text_content: string;
  is_accepted: boolean;
  created_at: string;
}

export interface Subscription {
  id: string;
  user_id: string;
  platform: 'android' | 'ios' | 'web';
  store_transaction_id: string | null;
  status: 'active' | 'expired' | 'cancelled' | 'grace_period';
  period_start: string;
  period_end: string;
  created_at: string;
  updated_at: string;
}

// Points config
export const POINTS = {
  post: 10,
  like_received: 2,
  comment: 3,
  help_response: 5,
  help_accepted: 15,
} as const;
