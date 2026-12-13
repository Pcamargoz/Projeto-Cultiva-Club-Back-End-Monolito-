package program;

import db.DB;
import db.dbIntegrityException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

public class application {
    static void main() {
        Connection conn = null;
        PreparedStatement st = null;
        try {
            conn = DB.getConnection();

            st = conn.prepareStatement(
                    "DELETE FROM department " +
                            "WHERE " +
                            "Id = ?");
            st.setInt(1,2);

            int rowsAffected = st.executeUpdate();
            System.out.println("Done ! Rows Affected: " + rowsAffected);
            
        }catch (SQLException e){
            throw new dbIntegrityException(e.getMessage());
        }
        finally {
            DB.closeStatement(st);
            DB.closeConnection();
        }
    }
}
