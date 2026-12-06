-- Makes the users
INSERT INTO users (username, role, display_name) VALUES
 ('Jonesy', 'referee', 'David Jones'),
 ('LincolnLog', 'referee', 'Lincoln Park'),
 ('StolenPB', 'auditor', 'Jimmy Buffett'),
 ('KingOfJazz', 'admin', 'Nat King Cole');

-- Makes the players
 INSERT INTO players (gamer_tag, team_name, is_flagged, legal_name, tax_id_last4) VALUES
 ('Downpour11', 'SirenSnails', FALSE, 'Jose Davis', '4821'),
 ('Virtrex', 'MW Green', FALSE, 'Jake Thompson', '1937'),
 ('FLapinski', 'Animal House', TRUE, 'Franklin Lapinski', '7765'),
 ('OKMBlu', 'Blue Man Group', FALSE, 'Nathan Moore', '3052');

-- Makes the matches
 INSERT INTO matches (player1_id, player2_id, score_p1, score_p2, status) VALUES
 (1, 2, 13, 9,  'FINAL'),    -- 1: winner Downpour11 - pay already added in prize_payouts
 (3, 4, 13, 11, 'FINAL'),    -- 2: winner FLapinski - flagged and payout must be blocked
 (4, 1, 13, 7,  'FINAL'),    -- 3: winner OKMBlu
 (2, 4, 0,  0,  'PENDING');  -- 4: not finished

-- Makes the anti-cheat log
 INSERT INTO anti_cheat_logs (player_id, ban_flag, cheat_telemetry, logged_by) VALUES
 (3, TRUE, 'Aimbot signature in round 2; game detected foreign software.', 'StolenPB');

-- Makes the prize payout
 INSERT INTO prize_payouts (match_id, winner_id, amount, routing_number, approved_by) VALUES
 (1, 1, 100000.47, '123456780', 'KingOfJazz');