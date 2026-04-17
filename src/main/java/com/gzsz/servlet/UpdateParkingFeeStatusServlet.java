package com.gzsz.servlet;

import com.gzsz.dao.ParkingFeeDao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

@WebServlet("/updateParkingFeeStatus")
public class UpdateParkingFeeStatusServlet extends HttpServlet {

    private ParkingFeeDao feeDao = new ParkingFeeDao();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        String idStr = request.getParameter("id");
        String statusStr = request.getParameter("status");

        if (idStr == null || statusStr == null) {
            out.print("{\"success\": false, \"message\": \"参数缺失\"}");
            return;
        }

        int id, status;
        try {
            id = Integer.parseInt(idStr);
            status = Integer.parseInt(statusStr);
        } catch (NumberFormatException e) {
            out.print("{\"success\": false, \"message\": \"参数格式错误\"}");
            return;
        }

        boolean success = feeDao.updateStatus(id, status);
        if (success) {
            out.print("{\"success\": true, \"message\": \"更新成功\"}");
        } else {
            out.print("{\"success\": false, \"message\": \"更新失败，可能记录不存在\"}");
        }
    }
}