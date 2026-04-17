package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

public class SearchServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String medicineName = request.getParameter("medicineName");
        String startDate = request.getParameter("startDate");
        String endDate = request.getParameter("endDate");
        String supplierName = request.getParameter("supplierName");
        String quantity = request.getParameter("quantity");
        String quantityOut = request.getParameter("quantityOut");

        String sql = "SELECT " +
                "msi.id AS 入库ID, msi.medicine_name AS 药品名称, msi.quantity AS 入库数量, " +
                "msi.in_date AS 入库日期, sup.supplier_name AS 供应商名称, " +
                "msout.out_id AS 出库ID, msout.quantity_out AS 出库数量, msout.out_date AS 出库日期 " +
                "FROM medicine_stock_in1 msi " +
                "JOIN pharma_suppliers1 sup ON msi.supplier_id = sup.supplier_id " +
                "LEFT JOIN medicine_stock_out1 msout ON msi.medicine_name = msout.medicine_name " +
                "WHERE msi.medicine_name LIKE ? " +
                "AND sup.supplier_name = ? " +
                "AND msi.quantity >= ? " +
                "AND (msout.quantity_out >= ? OR msout.quantity_out IS NULL) " +
                "AND msi.in_date >= ? " +
                "AND (msout.out_date <= ? OR msout.out_date IS NULL)";

        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {

            // 设置参数（处理空值）
            pstmt.setString(1, "%" + (medicineName != null ? medicineName : "") + "%");
            pstmt.setString(2, supplierName != null ? supplierName : "");
            pstmt.setInt(3, quantity != null && !quantity.isEmpty() ? Integer.parseInt(quantity) : 0);
            pstmt.setInt(4, quantityOut != null && !quantityOut.isEmpty() ? Integer.parseInt(quantityOut) : 0);
            pstmt.setDate(5, startDate != null && !startDate.isEmpty() ? Date.valueOf(startDate) : Date.valueOf("1970-01-01"));
            pstmt.setDate(6, endDate != null && !endDate.isEmpty() ? Date.valueOf(endDate) : Date.valueOf("2100-12-31"));

            ResultSet rs = pstmt.executeQuery();
            request.setAttribute("searchResults", rs);
            request.getRequestDispatcher("searchResults1.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "查询失败：" + e.getMessage());
            request.getRequestDispatcher("searchResults.jsp").forward(request, response);
        }
    }
}