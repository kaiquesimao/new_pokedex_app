CREATE TABLE daily_attempts (
  user_id TEXT NOT NULL,
  date_key TEXT NOT NULL,
  pokemon_id INTEGER NOT NULL CHECK (pokemon_id > 0),
  selected_option_id INTEGER NOT NULL CHECK (selected_option_id > 0),
  correct INTEGER NOT NULL CHECK (correct IN (0, 1)),
  answered_at TEXT NOT NULL,
  PRIMARY KEY (user_id, date_key),
  FOREIGN KEY (user_id) REFERENCES public_players(user_id)
);

CREATE TABLE daily_streaks (
  user_id TEXT PRIMARY KEY,
  current_streak INTEGER NOT NULL DEFAULT 0 CHECK (current_streak >= 0),
  best_streak INTEGER NOT NULL DEFAULT 0 CHECK (best_streak >= 0),
  total_wins INTEGER NOT NULL DEFAULT 0 CHECK (total_wins >= 0),
  last_completed_date TEXT,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (user_id) REFERENCES public_players(user_id)
);

CREATE INDEX daily_streaks_order_idx ON daily_streaks (current_streak DESC, best_streak DESC, updated_at ASC, user_id ASC);
