package com.gzsz.servlet;

import com.gzsz.util.DBUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.math.BigDecimal;
import java.sql.Date;

@WebServlet("/ManagerFeeCollectServlet")
public class ManagerFeeCollectServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        if ("addFee".equals(action)) {
            addFee(request, response);
        } else {
            response.sendRedirect("manager_fee_collect.jsp");
        }
    }

    private void addFee(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer adminId = (Integer) session.getAttribute("userId");
        if (adminId == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        String houseIdStr = request.getParameter("houseId");
        String paymentType = request.getParameter("paymentType");
        String amountStr = request.getParameter("amount");
        String periodStartStr = request.getParameter("periodStart");
        String periodEndStr = request.getParameter("periodEnd");

        // 校验公共参数
        if (houseIdStr == null || houseIdStr.isEmpty() ||
                paymentType == null || paymentType.isEmpty() ||
                periodStartStr == null || periodStartStr.isEmpty() ||
                periodEndStr == null || periodEndStr.isEmpty()) {
            request.setAttribute("error", "带*号为必填项，请完整填写");
            request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
            return;
        }

        int houseId = Integer.parseInt(houseIdStr);
        Date periodStart = Date.valueOf(periodStartStr);
        Date periodEnd = Date.valueOf(periodEndStr);
        if (periodStart.after(periodEnd)) {
            request.setAttribute("error", "费用结束日期不能早于开始日期");
            request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
            return;
        }

        try {
            // 根据费用类型处理
            if ("water".equals(paymentType)) {
                String usageStr = request.getParameter("usage");
                String billMonth = request.getParameter("billMonth");
                if (usageStr == null || usageStr.isEmpty() || billMonth == null || billMonth.isEmpty()) {
                    request.setAttribute("error", "水费需要填写用水量和账单月份");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                double usage = Double.parseDouble(usageStr);
                if (usage <= 0) {
                    request.setAttribute("error", "用水量必须大于0");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                // 插入 water_bill 表
                int waterBillId = DBUtil.insertWaterBill(houseId, usage, billMonth, adminId);
                if (waterBillId <= 0) {
                    request.setAttribute("error", "水费账单生成失败");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                // 插入 payments 记录，关联 water_bill_id
                double fee = usage * DBUtil.getWaterPrice();
                String paymentNo = DBUtil.generatePaymentNo();
                String sql = "INSERT INTO payments (house_id, water_bill_id, payment_no, payment_type, amount, " +
                        "period_start, period_end, status, create_time, create_by) " +
                        "VALUES (?, ?, ?, 'water', ?, ?, ?, 'unpaid', NOW(), ?)";
                int result = DBUtil.executeUpdate(sql, houseId, waterBillId, paymentNo, fee, periodStart, periodEnd, adminId);
                if (result > 0) {
                    request.setAttribute("success", "水费账单生成成功！");
                } else {
                    request.setAttribute("error", "水费账单生成失败");
                }
            } else if ("electricity".equals(paymentType)) {
                String usageStr = request.getParameter("usage");
                String billMonth = request.getParameter("billMonth");
                if (usageStr == null || usageStr.isEmpty() || billMonth == null || billMonth.isEmpty()) {
                    request.setAttribute("error", "电费需要填写用电量和账单月份");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                double usage = Double.parseDouble(usageStr);
                if (usage <= 0) {
                    request.setAttribute("error", "用电量必须大于0");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                // 插入 electricity_bill 表
                int electricityBillId = DBUtil.insertElectricityBill(houseId, usage, billMonth, adminId);
                if (electricityBillId <= 0) {
                    request.setAttribute("error", "电费账单生成失败");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                // 插入 payments 记录，关联 electricity_bill_id
                double fee = usage * DBUtil.getElectricityPrice();
                String paymentNo = DBUtil.generatePaymentNo();
                String sql = "INSERT INTO payments (house_id, electricity_bill_id, payment_no, payment_type, amount, " +
                        "period_start, period_end, status, create_time, create_by) " +
                        "VALUES (?, ?, ?, 'electricity', ?, ?, ?, 'unpaid', NOW(), ?)";
                int result = DBUtil.executeUpdate(sql, houseId, electricityBillId, paymentNo, fee, periodStart, periodEnd, adminId);
                if (result > 0) {
                    request.setAttribute("success", "电费账单生成成功！");
                } else {
                    request.setAttribute("error", "电费账单生成失败");
                }
            } else {
                // 其他类型：物业费、维修费、停车费
                String amountStrValue = request.getParameter("amount");
                if (amountStrValue == null || amountStrValue.isEmpty()) {
                    request.setAttribute("error", "请输入金额");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                BigDecimal amount;
                try {
                    amount = new BigDecimal(amountStrValue);
                    if (amount.compareTo(BigDecimal.ZERO) <= 0) {
                        throw new NumberFormatException();
                    }
                } catch (NumberFormatException e) {
                    request.setAttribute("error", "金额必须是正数");
                    request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
                    return;
                }
                int result = DBUtil.insertGeneralPayment(houseId, paymentType, amount, periodStart, periodEnd, adminId);
                if (result > 0) {
                    request.setAttribute("success", "账单生成成功！");
                } else {
                    request.setAttribute("error", "账单生成失败，请重试");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "系统错误：" + e.getMessage());
        }
        request.getRequestDispatcher("manager_fee_collect.jsp").forward(request, response);
    }
}