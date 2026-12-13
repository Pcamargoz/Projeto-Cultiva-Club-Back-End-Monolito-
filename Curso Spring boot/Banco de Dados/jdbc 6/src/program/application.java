package program;

import db.DB;
import db.DbException;
import db.dbIntegrityException;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;
import java.sql.Statement;

public class application {
    static void main() {
        Connection conn = null;
        Statement st = null;
        try {
            conn = DB.getConnection();
            // nao e para confirmar as operações automaticamente
            conn.setAutoCommit(false);
            st = conn.createStatement();

            int rows1 = st.executeUpdate("UPDATE seller SET BaseSalary = 2090 WHERE DepartmentId = 1");

            // forçando um erro
            /* int x = 1;
            if (x < 2){
                throw new SQLException("Fake error");
            }
            */

            int rows2 = st.executeUpdate("UPDATE seller SET BaseSalary = 3090 WHERE DepartmentId = 2");

            conn.commit();
            // mostrando quantas linhas foi alterada nesta operação
            System.out.println("rws1 " + rows1);
            System.out.println("rws2 " + rows2);


        }catch (SQLException e){
            try {
                conn.rollback();
                throw new DbException("Transaction roolledback by :" + e.getMessage());
            } catch (SQLException ex) {
                throw new DbException("Error try to roll back by :" + ex.getMessage());
            }
        }
        finally {
            DB.closeStatement(st);
            DB.closeConnection();
        }
    }
}
