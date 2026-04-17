package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.Date;
import java.sql.PreparedStatement;

@WebServlet("/ManagerOwnerServlet")
public class ManagerOwnerServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        if ("updateOwner".equals(action)) {
            updateOwner(request, response);
        } else {
            response.sendRedirect("manager_owner_list.jsp");
        }
    }

    private void updateOwner(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int ownerId = Integer.parseInt(request.getParameter("id"));
        String name = request.getParameter("name");
        int gender = Integer.parseInt(request.getParameter("gender"));
        String idCard = request.getParameter("idCard");
        String birthDate = request.getParameter("birthDate");
        String phone = request.getParameter("phone");
        String email = request.getParameter("email");
        String wechat = request.getParameter("wechat");
        String emergencyContact = request.getParameter("emergencyContact");
        String emergencyPhone = request.getParameter("emergencyPhone");
        String nationality = request.getParameter("nationality");
        String address = request.getParameter("address");
        String maritalStatus = request.getParameter("maritalStatus");
        String education = request.getParameter("education");
        String occupation = request.getParameter("occupation");
        String buildingNumber = request.getParameter("buildingNumber");
        String unitNo = request.getParameter("unitNo");
        String floorNoStr = request.getParameter("floorNo");
        String roomNumber = request.getParameter("roomNumber");
        String roomType = request.getParameter("roomType");
        String areaStr = request.getParameter("area");
        String roomStatus = request.getParameter("roomStatus");
        String moveInDate = request.getParameter("moveInDate");
        String contractStartDate = request.getParameter("contractStartDate");
        String contractEndDate = request.getParameter("contractEndDate");
        String ownershipType = request.getParameter("ownershipType");
        String propertyRightNo = request.getParameter("propertyRightNo");
        String remark = request.getParameter("remark");
        int status = Integer.parseInt(request.getParameter("status"));

        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE owner SET name=?, gender=?, id_card=?, birth_date=?, phone=?, email=?, wechat=?, " +
                    "emergency_contact=?, emergency_phone=?, nationality=?, address=?, marital_status=?, education=?, " +
                    "occupation=?, building_number=?, unit_no=?, floor_no=?, room_number=?, room_type=?, area=?, " +
                    "room_status=?, move_in_date=?, contract_start_date=?, contract_end_date=?, ownership_type=?, " +
                    "property_right_no=?, remark=?, status=?, update_time=NOW() WHERE id=?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, name);
            pstmt.setInt(2, gender);
            pstmt.setString(3, idCard);
            pstmt.setDate(4, birthDate != null && !birthDate.isEmpty() ? Date.valueOf(birthDate) : null);
            pstmt.setString(5, phone);
            pstmt.setString(6, email);
            pstmt.setString(7, wechat);
            pstmt.setString(8, emergencyContact);
            pstmt.setString(9, emergencyPhone);
            pstmt.setString(10, nationality);
            pstmt.setString(11, address);
            pstmt.setString(12, maritalStatus);
            pstmt.setString(13, education);
            pstmt.setString(14, occupation);
            pstmt.setString(15, buildingNumber);
            pstmt.setString(16, unitNo);
            pstmt.setInt(17, floorNoStr != null && !floorNoStr.isEmpty() ? Integer.parseInt(floorNoStr) : 0);
            pstmt.setString(18, roomNumber);
            pstmt.setString(19, roomType);
            pstmt.setDouble(20, areaStr != null && !areaStr.isEmpty() ? Double.parseDouble(areaStr) : 0.0);
            pstmt.setString(21, roomStatus);
            pstmt.setDate(22, moveInDate != null && !moveInDate.isEmpty() ? Date.valueOf(moveInDate) : null);
            pstmt.setDate(23, contractStartDate != null && !contractStartDate.isEmpty() ? Date.valueOf(contractStartDate) : null);
            pstmt.setDate(24, contractEndDate != null && !contractEndDate.isEmpty() ? Date.valueOf(contractEndDate) : null);
            pstmt.setString(25, ownershipType);
            pstmt.setString(26, propertyRightNo);
            pstmt.setString(27, remark);
            pstmt.setInt(28, status);
            pstmt.setInt(29, ownerId);

            int rows = pstmt.executeUpdate();
            if (rows > 0) {
                response.sendRedirect("manager_owner_list.jsp?success=业主信息更新成功");
            } else {
                response.sendRedirect("manager_owner_edit.jsp?id=" + ownerId + "&error=更新失败，请重试");
            }
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect("manager_owner_edit.jsp?id=" + ownerId + "&error=系统错误：" + e.getMessage());
        } finally {
            DBUtil.close(null, pstmt, conn);
        }
    }
}