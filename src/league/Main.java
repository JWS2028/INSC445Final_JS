package league;

import java.sql.*;
import java.util.*;

public class Main {
    public static void main(String[] args) {
        String cmd = args.length > 0 ? args[0] : "";
        boolean ok = (cmd.equals("search") && args.length >= 4)
                  || (cmd.equals("add") && args.length >= 3);
        if (!ok) {
            System.err.println("Usage: search <table> <col> <value> [cols] | add <table> col=val ...");
            return;
        }
        try (Connection conn = Db.connect()) {
            if (cmd.equals("search")) {
                List<String> cols = args.length > 4 ? Arrays.asList(args[4].split(",")) : null;
                List<Map<String, Object>> rows = Db.search(conn, args[1], args[2], args[3], cols);
                if (rows.isEmpty()) System.out.println("(no rows)");
                for (Map<String, Object> row : rows) System.out.println(row);
            } else {
                Map<String, String> row = new LinkedHashMap<>();
                for (int i = 2; i < args.length; i++) {
                    String[] kv = args[i].split("=", 2);
                    if (kv.length != 2) throw new IllegalArgumentException("Expected col=value: " + args[i]);
                    row.put(kv[0], kv[1]);
                }
                System.out.println(Db.add(conn, args[1], row) + " row(s) added");
            }
        } catch (SQLException e) {
            System.out.println("DENIED/ERROR: " + e.getMessage());
        } catch (IllegalArgumentException e) {
            System.out.println("REJECTED: " + e.getMessage());
        }
    }
}
