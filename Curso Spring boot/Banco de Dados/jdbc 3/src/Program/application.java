package Program;

import db.DB;

import java.sql.*;
import java.text.ParseException;
import java.text.SimpleDateFormat;

public class application {
    static void main() {
        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM/yyyy");
        Connection conn = null;
        PreparedStatement st = null;
        try{
            conn = DB.getConnection();
            /*
            st = conn.prepareStatement(
                    "INSERT INTO seller "
                            + "(Name, Email, BirthDate, BaseSalary, DepartmentId) "
                            + "VALUES (?, ?, ?, ?, ?)",
                            Statement.RETURN_GENERATED_KEYS);


            st.setString(1,"Carl Purple");
            st.setString(2,"carl@gmail.com");
            st.setDate(3, new java.sql.Date(sdf.parse("22/04/1985").getTime()));
            st.setDouble(4,3000.0);
            st.setInt(5,4);
            */
            // inserindo na tabela do departamento e retornando mais de uma key por conta de ter adicionado dois dados
             st = conn.prepareStatement("insert into department (Name) values ('D1'), ('D2')",
                     Statement.RETURN_GENERATED_KEYS);

            // para saber quantas linhas foram adicionadas no banco de dados
            int rowsAffected = st.executeUpdate();
            if(rowsAffected > 0){
                ResultSet rs = st.getGeneratedKeys();
                while (rs.next()){
                    // quero o valor da primeira coluna
                    int id = rs.getInt(1);
                    System.out.println("Done ! ID = " + id);

                }
            }
            else {
                System.out.println("No rows Affected");
            }
        }
        catch (SQLException e){
            e.printStackTrace();
        }
        finally {
            DB.closeStatement(st);
            // fechar a conexão sempre por ultimo
            DB.closeConnection();

        }


    }
}
