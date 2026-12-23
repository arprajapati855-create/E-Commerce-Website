
package com.ecomerce.config;

import java.sql.Connection;
import java.sql.DriverManager;

public class DBConnection {

    private static Connection con;

    public static Connection getConnection() {

        try {

            Class.forName("com.mysql.cj.jdbc.Driver");

            con = DriverManager.getConnection(
                "jdbc:mysql://localhost:3306/ecomerce_db",
                "root",
                "jerry"
            );

            System.out.println("Database Connected Successfully");

        } catch (Exception e) {

            System.out.println(e);

        }

        return con;
    }
}
