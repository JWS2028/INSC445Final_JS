CREATE ROLE league_referee LOGIN PASSWORD :'referee_pw';
CREATE ROLE league_auditor LOGIN PASSWORD :'auditor_pw';
CREATE ROLE league_admin   LOGIN PASSWORD :'admin_pw';

REVOKE ALL ON ALL TABLES IN SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO league_referee, league_auditor, league_admin;

-- REFEREE: scores only
GRANT SELECT (id, gamer_tag, team_name) ON players TO league_referee;
GRANT SELECT, INSERT ON matches TO league_referee;
GRANT UPDATE (score_p1, score_p2, status) ON matches TO league_referee;
GRANT USAGE ON SEQUENCE matches_id_seq TO league_referee;

-- AUDITOR: investigates and flags; cannot see legal/tax info or payouts
GRANT SELECT (id, gamer_tag, team_name, is_flagged) ON players TO league_auditor;
GRANT UPDATE (is_flagged) ON players TO league_auditor;
GRANT SELECT ON matches TO league_auditor;
GRANT SELECT, INSERT ON anti_cheat_logs TO league_auditor;
GRANT UPDATE (hwid_ban_flag) ON anti_cheat_logs TO league_auditor;
GRANT USAGE ON SEQUENCE anti_cheat_logs_id_seq TO league_auditor;

-- ADMIN: sees player data and issues payouts; cannot flag/unflag or see anti-cheat logs
GRANT SELECT ON players, matches, prize_payouts TO league_admin;
GRANT INSERT ON prize_payouts TO league_admin;
GRANT USAGE ON SEQUENCE prize_payouts_id_seq TO league_admin;
GRANT SELECT, INSERT, UPDATE ON users TO league_admin;
GRANT USAGE ON SEQUENCE users_id_seq TO league_admin;
