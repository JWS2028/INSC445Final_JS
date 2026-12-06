/* Roles
  Refs: Updates match scores. Cannot see anti-cheat logs or payouts.
  Auditors: Reads/writes anti-cheat logs and flags players. Cannot issue payouts.
  Admins: Sees player legal/tax info and issues payouts (unless player is flagged).
 */

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    role VARCHAR(30) NOT NULL,
    display_name VARCHAR(100) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE players (
    id SERIAL PRIMARY KEY,
    gamer_tag VARCHAR(50) UNIQUE NOT NULL,
    team_name VARCHAR(50) NOT NULL,
    is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
    legal_name VARCHAR(100) NOT NULL,   -- Sensitive
    tax_id_last4 VARCHAR(4) NOT NULL      -- Sensitive
);

CREATE TABLE matches (
    id SERIAL PRIMARY KEY,
    player1_id INT NOT NULL REFERENCES players(id),
    player2_id INT NOT NULL REFERENCES players(id),
    score_p1 INT NOT NULL DEFAULT 0,
    score_p2 INT NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING','LIVE','FINAL')),
    CHECK (player1_id <> player2_id)
);

-- Auditors only
CREATE TABLE anti_cheat_logs (
    id SERIAL PRIMARY KEY,
    player_id INT NOT NULL REFERENCES players(id),
    hwid_ban_flag BOOLEAN NOT NULL DEFAULT FALSE,
    cheat_telemetry TEXT NOT NULL,
    logged_by VARCHAR(50) NOT NULL DEFAULT current_user
);

-- Admins only
CREATE TABLE prize_payouts (
    id SERIAL PRIMARY KEY,
    match_id INT NOT NULL REFERENCES matches(id),
    winner_id INT NOT NULL REFERENCES players(id),
    amount DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    routing_number VARCHAR(20) NOT NULL,  -- Sensitive
    approved_by VARCHAR(50) NOT NULL DEFAULT current_user
);

-- Function to check the payout conditions
-- This should hopefully run automaticly 
CREATE FUNCTION check_payout() RETURNS trigger AS '
DECLARE
    real_winner INT;
BEGIN
    SELECT CASE
               WHEN status = ''COMPLETED'' AND score_p1 > score_p2 THEN player1_id
               WHEN status = ''COMPLETED'' AND score_p2 > score_p1 THEN player2_id
           END
    INTO real_winner
    FROM matches
    WHERE id = NEW.match_id;

    IF real_winner IS NULL OR real_winner <> NEW.winner_id THEN
        RAISE EXCEPTION ''Payout blocked: match is not completed or this player did not win'';
    END IF;

    IF (SELECT is_flagged FROM players WHERE id = NEW.winner_id) THEN
        RAISE EXCEPTION ''Payout blocked: this player is flagged'';
    END IF;

    RETURN NEW;
END;
' LANGUAGE plpgsql;

CREATE TRIGGER trg_check_payout
    BEFORE INSERT ON prize_payouts
    FOR EACH ROW EXECUTE FUNCTION check_payout();
