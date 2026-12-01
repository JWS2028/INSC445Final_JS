/* Roles
  Refs: Updates match scores. Cannot see anti-cheat logs or payouts.
  Auditors: Reads/writes anti-cheat logs and flags players. Cannot issue payouts.
  Admins: Sees player legal/tax info and issues payouts (unless player is flagged).
 */

-- This makes it so users can log in
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,  -- Idk if i should do it this way / just do pass
    role VARCHAR(30) NOT NULL,
    display_name VARCHAR(100) NOT NULL
);

-- Players table
CREATE TABLE players (
    id SERIAL PRIMARY KEY,
    gamer_tag VARCHAR(50) UNIQUE NOT NULL,
    team_name VARCHAR(50) NOT NULL,
    is_flagged BOOLEAN DEFAULT FALSE,
    legal_name VARCHAR(100) NOT NULL,        -- Sensitive
    tax_id_last4 VARCHAR(4) NOT NULL         -- Sensitive
);

-- Matches table
CREATE TABLE matches (
    id SERIAL PRIMARY KEY,
    player1_id INT REFERENCES players(id),
    player2_id INT REFERENCES players(id),
    score_p1 INT DEFAULT 0,
    score_p2 INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'PENDING'
);

-- Anti-Cheat Logs table    Auditors and Admins wont be able to see this table
CREATE TABLE anti_cheat_logs (
    id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(id),
    hwid_ban_flag BOOLEAN DEFAULT FALSE,
    cheat_telemetry TEXT NOT NULL,
    logged_by VARCHAR(50) NOT NULL
);

-- Prize payouts table
CREATE TABLE prize_payouts (
    id SERIAL PRIMARY KEY,
    match_id INT REFERENCES matches(id),
    winner_id INT REFERENCES players(id),
    amount DECIMAL(10, 2) NOT NULL,
    routing_number VARCHAR(20) NOT NULL,     -- Sensitive
    approved_by VARCHAR(50) NOT NULL
);

/* To do
 Make objects for the tables
*/