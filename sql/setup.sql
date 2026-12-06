/* Roles
  Referees: Update match scores. Cannot see anti-cheat logs, payouts, or legal/tax info.
  Auditors: Read/write anti-cheat logs and flag players. Cannot issue payouts.
  Admins:   See player legal/tax info and issue payouts (unless player is flagged).
 */

CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    role VARCHAR(30) NOT NULL,
    display_name VARCHAR(100) NOT NULL
);

CREATE TABLE players (
    id SERIAL PRIMARY KEY,
    gamer_tag VARCHAR(50) UNIQUE NOT NULL,
    team_name VARCHAR(50) NOT NULL,
    is_flagged BOOLEAN DEFAULT FALSE,
    legal_name VARCHAR(100) NOT NULL,        -- Sensitive
    tax_id_last4 VARCHAR(4) NOT NULL         -- Sensitive
);

CREATE TABLE matches (
    id SERIAL PRIMARY KEY,
    player1_id INT REFERENCES players(id),
    player2_id INT REFERENCES players(id),
    score_p1 INT DEFAULT 0,
    score_p2 INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'PENDING'
);

-- Anti-cheat logs: ONLY auditors can see this table (sensitive)
CREATE TABLE anti_cheat_logs (
    id SERIAL PRIMARY KEY,
    player_id INT REFERENCES players(id),
    hwid_ban_flag BOOLEAN DEFAULT FALSE,
    cheat_telemetry TEXT NOT NULL,
    logged_by VARCHAR(50) NOT NULL
);

CREATE TABLE prize_payouts (
    id SERIAL PRIMARY KEY,
    match_id INT REFERENCES matches(id),
    winner_id INT REFERENCES players(id),
    amount DECIMAL(10, 2) NOT NULL,
    routing_number VARCHAR(20) NOT NULL,     -- Sensitive
    approved_by VARCHAR(50) NOT NULL
);

-- Rules: only the real winner can be paid, and never a flagged player.
CREATE FUNCTION check_payout() RETURNS trigger AS $$
DECLARE
    real_winner INT;
BEGIN
    SELECT CASE
               WHEN score_p1 > score_p2 THEN player1_id
               WHEN score_p2 > score_p1 THEN player2_id
           END
    INTO real_winner
    FROM matches
    WHERE id = NEW.match_id;

    IF real_winner IS NULL OR real_winner <> NEW.winner_id THEN
        RAISE EXCEPTION 'Payout blocked: this player did not win this match';
    END IF;

    IF (SELECT is_flagged FROM players WHERE id = NEW.winner_id) THEN
        RAISE EXCEPTION 'Payout blocked: this player is flagged';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_payout
    BEFORE INSERT ON prize_payouts
    FOR EACH ROW EXECUTE FUNCTION check_payout();