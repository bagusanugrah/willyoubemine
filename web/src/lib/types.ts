export interface AppSession {
  id: string;
  name: string;
  intro_title: string;
  intro_text: string;
  default_ending_text?: string;
  allow_multiple_submissions: boolean;
  is_published: boolean;
  is_answered: boolean;
  requires_access_key?: boolean;
  sound_url?: string;
  created_at?: string;
  updated_at?: string;
}

export interface QuestionOption {
  id: string;
  text: string;
  next_action: 'question' | 'ending';
  target_question_id?: string | null;
  ending_text?: string | null;
}

export interface Question {
  id: string;
  session_id?: string;
  order_index: number;
  question_text: string;
  type: 'choice' | 'text';
  options: QuestionOption[];
  next_action?: 'question' | 'ending';
  target_question_id?: string | null;
  ending_text?: string | null;
  is_first?: boolean;
}

export interface AppConfig {
  id: number;
  auth_passcode?: string;
  fonnte_token?: string;
  target_phone?: string;
  sender_name?: string;
  recipient_name?: string;
  updated_at?: string;
}

export interface AnswerItem {
  question_id: string;
  question_text: string;
  answer: string;
  answered_at: string;
}

export interface SubmissionPayload {
  session_id: string;
  client_session_id: string;
  answers: AnswerItem[];
  final_ending_text: string;
  device_info?: string;
  access_key?: string;
}

export interface HistoryLetter {
  id: string;
  name: string;
  intro_title: string;
  intro_text: string;
  answered_at: string;
  final_ending_text?: string;
  requires_access_key?: boolean;
}
