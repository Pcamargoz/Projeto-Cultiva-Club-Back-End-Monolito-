package program;

import db.DB;

import java.sql.Connection;

public class application {
    static void main() {
        Connection conn = DB.getConnection();
        DB.closeConnection();
    }
}
