package com.gzsz.servlet;

import com.gzsz.dao.ParkingFeeDao;
import com.gzsz.entity.ParkingFee;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/parkingFeeList")
public class ParkingFeeListServlet extends HttpServlet {

    private static final int DEFAULT_PAGE_SIZE = 10;
    private ParkingFeeDao feeDao = new ParkingFeeDao();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        // 获取参数
        String pageStr = request.getParameter("page");
        String pageSizeStr = request.getParameter("pageSize");
        String plate = request.getParameter("plate");
        String statusParam = request.getParameter("status");

        int currentPage = 1;
        int pageSize = DEFAULT_PAGE_SIZE;

        if (pageStr != null && !pageStr.isEmpty()) {
            try {
                currentPage = Integer.parseInt(pageStr);
                if (currentPage < 1) currentPage = 1;
            } catch (NumberFormatException ignored) {}
        }
        if (pageSizeStr != null && !pageSizeStr.isEmpty()) {
            try {
                pageSize = Integer.parseInt(pageSizeStr);
                if (pageSize < 1) pageSize = DEFAULT_PAGE_SIZE;
            } catch (NumberFormatException ignored) {}
        }

        Integer status = null;
        if (statusParam != null && !statusParam.isEmpty()) {
            try {
                status = Integer.parseInt(statusParam);
            } catch (NumberFormatException ignored) {}
        }

        // 调用 DAO 获取数据
        List<ParkingFee> list = feeDao.findList(plate, status, currentPage, pageSize);
        int totalCount = feeDao.count(plate, status);
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);

        // 调试输出
        System.out.println("【DEBUG】totalCount = " + totalCount + ", list.size = " + list.size());

        // 设置请求属性
        request.setAttribute("list", list);
        request.setAttribute("currentPage", currentPage);
        request.setAttribute("pageSize", pageSize);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("plate", plate);
        request.setAttribute("statusParam", statusParam);

        // 转发到 JSP
        request.getRequestDispatcher("/manager_fee_park.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        doGet(request, response);
    }
}