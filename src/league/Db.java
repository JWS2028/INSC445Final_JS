package league;

import java.sql.*;
import java.util.*;

public class Db {
    // Allow-list: table and column names can't be parameterized,
    // so we only ever use names from this map.
    private static final Map<String, Set<String>> ALLOWED = Map.of(
        "users",           Set.of("id","username","role","display_name"),
        "players",         Set.of("id","gamer_tag","team_name","is_flagged","legal_name","tax_id_last4"),
        "matches",         Set.of("id","player1_id","player2_id","score_p1","score_p2","status"),
        "anti_cheat_logs", Set.of("id","player_id","hwid_ban_flag","cheat_telemetry","logged_by"),
        "prize_payouts",   Set.of("id","match_id","winner_id","amount","routing_number","approved_by")
    );

    // Which environment variable holds each role's password
    private static final Map<String, String> PW_VARS = Map.of(
        "referee", "LEAGUE_PW_REFEREE",
        "auditor", "LEAGUE_PW_AUDITOR",
        "admin",   "LEAGUE_PW_ADMIN"
    );

    // Read a required setting, or stop with a clear message
    private static String need(String name) {
        String v = System.getenv(name);
        if (v == null || v.isBlank()) {
            System.err.println("Missing required setting: " + name + " (see .env.example)");
            System.exit(1);
        }
        return v;
    }

    // Connect as the role chosen by DB_ROLE (referee, auditor, or admin)
    public static Connection connect() throws SQLException {
        String role = need("DB_ROLE");
        String pwVar = PW_VARS.get(role);
        if (pwVar == null) {
            System.err.println("DB_ROLE must be one of " + PW_VARS.keySet());
            System.exit(1);
        }
        // stringtype=unspecified lets Postgres convert text into numbers/booleans
        String url = "jdbc:postgresql://" + need("DB_HOST") + ":" + need("DB_PORT")
                   + "/" + need("DB_NAME") + "?stringtype=unspecified";
        return DriverManager.getConnection(url, "league_" + role, need(pwVar));
    }

    private static void checkTable(String t) {
        if (!ALLOWED.containsKey(t)) throw new IllegalArgumentException("Unknown table: " + t);
    }

    private static void checkColumn(String t, String c) {
        if (!ALLOWED.get(t).contains(c)) throw new IllegalArgumentException("Unknown column: " + c);
    }

    /** Insert one row into any allow-listed table. Values go in as parameters (?). */
    public static int add(Connection conn, String table, Map<String, String> row) throws SQLException {
        checkTable(table);
        if (row.isEmpty()) throw new IllegalArgumentException("No values given");

        List<String> cols = new ArrayList<>(row.keySet());
        for (String c : cols) checkColumn(table, c);

        String sql = "INSERT INTO " + table + " (" + String.join(", ", cols) + ") VALUES ("
                   + String.join(", ", Collections.nCopies(cols.size(), "?")) + ")";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            for (int i = 0; i < cols.size(); i++) {
                ps.setString(i + 1, row.get(cols.get(i)));
            }
            return ps.executeUpdate();
        }
    }

    /** Find rows where column = value. selectCols can be null, meaning all columns (*). */
    public static List<Map<String, Object>> search(Connection conn, String table, String column,
                                                   String value, List<String> selectCols) throws SQLException {
        checkTable(table);
        checkColumn(table, column);

        String cols = "*";
        if (selectCols != null && !selectCols.isEmpty()) {
            for (String c : selectCols) checkColumn(table, c);
            cols = String.join(", ", selectCols);
        }

        String sql = "SELECT " + cols + " FROM " + table + " WHERE " + column + " = ?";

        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, value);
            try (ResultSet rs = ps.executeQuery()) {
                List<Map<String, Object>> out = new ArrayList<>();
                ResultSetMetaData md = rs.getMetaData();
                while (rs.next()) {
                    Map<String, Object> r = new LinkedHashMap<>();
                    for (int i = 1; i <= md.getColumnCount(); i++) {
                        r.put(md.getColumnName(i), rs.getObject(i));
                    }
                    out.add(r);
                }
                return out;
            }
        }
    }
}