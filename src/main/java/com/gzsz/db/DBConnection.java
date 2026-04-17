// 修改后的 DBConnection.java（仅作备份，不再使用）
package com.gzsz.db;

import java.sql.Connection;
import java.sql.SQLException;

@Deprecated
public class DBConnection {
    /**
     * @deprecated 请使用 com.gzsz.util.DBUtil.getConnection() 替代
     */
    @Deprecated
    public static Connection getConnection() throws SQLException {
        System.err.println("警告：DBConnection 已弃用，请使用 DBUtil");
        return com.gzsz.util.DBUtil.getConnection();
    }

    /**
     * @deprecated 请使用 com.gzsz.util.DBUtil.close() 替代
     */
    @Deprecated
    public static void closeConnection(Connection conn) {
        com.gzsz.util.DBUtil.close(null, null, conn);
    }
}