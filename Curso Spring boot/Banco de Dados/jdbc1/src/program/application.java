package program;

import db.DB;

import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;

public class application {
    static void main() {
        // criando variaveis aonde vo usar statment e resulest
        Connection conn = null;
        // serve para executar um codigo fixo direcionado ao banco de dados
        Statement st = null;
        // serve como um filtro para pesquisa no banco de dados
        ResultSet rs = null;
        try{
            conn = DB.getConnection();

            // instanciei algo do tipo statment
            st = conn.createStatement();
            rs = st.executeQuery("select * from department");
            while (rs.next()){
                System.out.println(rs.getInt("Id") + ", " + rs.getString("Name"));

            }
        }
        catch (SQLException e){
            // imprimi o stacktrace com as mensagens de erro
            e.printStackTrace();
        }
        finally {
            // serve para fehcar as conexões com o banco de dados
            // uma boa pratica de segurança para nao ocorrer vazamento de dados
            DB.CloseResultSet(rs);
            DB.CloseStatment(st);
            DB.closeConnection();
        }
    }
}
