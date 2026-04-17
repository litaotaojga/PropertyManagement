package com.gzsz.servlet;

import com.gzsz.dao.HouseDAO;
import com.gzsz.model.House;
import com.google.gson.Gson;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet("/room")
@MultipartConfig
public class RoomServlet extends HttpServlet {
    private HouseDAO houseDAO;
    private Gson gson = new Gson();

    @Override
    public void init() throws ServletException {
        super.init();
        houseDAO = new HouseDAO();
    }

    // ========== doGet 处理查询请求 ==========
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String method = request.getParameter("method");

        if ("view".equals(method)) {
            viewRoom(request, response);
        } else if ("stats".equals(method)) {
            getRoomStats(request, response);
        } else if ("managerList".equals(method)) {   // [MODIFIED] 物业管理员列表
            listManagerRooms(request, response);
        } else {
            // 系统管理员列表（原有）
            listRooms(request, response);
        }
    }

    // ========== doPost 处理增删改请求 ==========
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String method = request.getParameter("method");
        Map<String, Object> result = new HashMap<>();

        try {
            switch (method) {
                // 系统管理员操作（原有）
                case "add": addRoom(request, response, result); break;
                case "update": updateRoom(request, response, result); break;
                case "delete": deleteRoom(request, response, result); break;
                case "batchDelete": batchDeleteRooms(request, response, result); break;

                // [MODIFIED] 物业管理员操作
                case "managerAdd": managerAddRoom(request, response, result); break;
                case "managerUpdate": managerUpdateRoom(request, response, result); break;
                case "managerDelete": managerDeleteRoom(request, response, result); break;
                case "managerBatchDelete": managerBatchDeleteRooms(request, response, result); break;

                default:
                    result.put("success", false);
                    result.put("message", "无效的操作");
            }
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "服务器错误: " + e.getMessage());
            e.printStackTrace();
        }

        PrintWriter out = response.getWriter();
        out.print(gson.toJson(result));
        out.flush();
    }

    // ========== 系统管理员：房间列表 ==========
    private void listRooms(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String houseNo = request.getParameter("houseNo");
            String buildingNo = request.getParameter("buildingNo");
            String status = request.getParameter("status");

            Map<String, Object> params = new HashMap<>();
            if (houseNo != null && !houseNo.trim().isEmpty()) {
                params.put("houseNo", houseNo.trim());
            }
            if (buildingNo != null && !buildingNo.trim().isEmpty()) {
                params.put("buildingNo", buildingNo.trim());
            }
            if (status != null && !status.trim().isEmpty()) {
                params.put("status", status.trim());
            }

            List<House> houseList = houseDAO.getHouseList(params);
            int totalCount = houseDAO.getTotalHouseCount();
            Map<String, Integer> statusCount = houseDAO.getHouseCountByStatus();
            List<House> recentHouses = houseDAO.getRecentHouses(5);

            // [MODIFIED] 为系统管理员加载小区列表（用于添加/编辑时的下拉选择）
            // 假设存在 CommunityDAO 和 Community 类，此处加载所有小区
            // 若没有小区表，可注释掉或使用默认值。以下为示例代码：
            /*
            CommunityDAO communityDAO = new CommunityDAO();
            List<Community> communityList = communityDAO.getAllCommunities();
            request.setAttribute("communityList", communityList);
            */

            request.setAttribute("houseList", houseList);
            request.setAttribute("totalCount", totalCount);
            request.setAttribute("statusCount", statusCount);
            request.setAttribute("recentHouses", recentHouses);

            RequestDispatcher dispatcher = request.getRequestDispatcher("/admin_room_manage.jsp");
            dispatcher.forward(request, response);

        } catch (Exception e) {
            request.setAttribute("errorMsg", "获取房间列表失败: " + e.getMessage());
            request.getRequestDispatcher("/admin_room_manage.jsp").forward(request, response);
        }
    }

    // ========== [MODIFIED] 物业管理员：房间列表（按小区过滤） ==========
    private void listManagerRooms(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendRedirect("login.jsp");
            return;
        }

        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            request.setAttribute("errorMsg", "未关联小区，无法查看房间列表");
            request.getRequestDispatcher("/manager_room_manage.jsp").forward(request, response);
            return;
        }

        try {
            String houseNo = request.getParameter("houseNo");
            String status = request.getParameter("status");

            Map<String, Object> params = new HashMap<>();
            params.put("communityId", communityId);
            if (houseNo != null && !houseNo.trim().isEmpty()) {
                params.put("houseNo", houseNo.trim());
            }
            if (status != null && !status.trim().isEmpty()) {
                params.put("status", status.trim());
            }

            List<House> houseList = houseDAO.getHouseListByCommunity(params);
            int totalCount = houseDAO.getHouseCountByCommunity(communityId);
            Map<String, Integer> statusCount = houseDAO.getHouseStatusCountByCommunity(communityId);
            List<House> recentHouses = houseDAO.getRecentHousesByCommunity(communityId, 5);

            request.setAttribute("houseList", houseList);
            request.setAttribute("totalCount", totalCount);
            request.setAttribute("statusCount", statusCount);
            request.setAttribute("recentHouses", recentHouses);

            request.getRequestDispatcher("/manager_room_manage.jsp").forward(request, response);

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMsg", "获取房间列表失败: " + e.getMessage());
            request.getRequestDispatcher("/manager_room_manage.jsp").forward(request, response);
        }
    }

    // ========== 查看房间详情 ==========
    private void viewRoom(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ... 原有代码，保持不变（注意：系统管理员查看详情，物业管理员有独立方法？）
        // 若物业管理员也需要查看详情，应增加 managerView 分支，此处略，可按需添加。
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            House house = houseDAO.getHouseById(id);
            if (house != null) {
                request.setAttribute("house", house);
                request.getRequestDispatcher("/admin_room_detail.jsp").forward(request, response);
            } else {
                response.sendRedirect("room?method=list&error=房间不存在");
            }
        } catch (Exception e) {
            response.sendRedirect("room?method=list&error=" + e.getMessage());
        }
    }

    // ========== 获取统计信息（系统管理员） ==========
    private void getRoomStats(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ... 原有代码，保持不变
        response.setContentType("application/json;charset=UTF-8");
        Map<String, Object> result = new HashMap<>();
        try {
            int totalCount = houseDAO.getTotalHouseCount();
            Map<String, Integer> statusCount = houseDAO.getHouseCountByStatus();
            List<House> recentHouses = houseDAO.getRecentHouses(5);
            result.put("success", true);
            result.put("totalCount", totalCount);
            result.put("statusCount", statusCount);
            result.put("recentHouses", recentHouses);
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "获取统计信息失败: " + e.getMessage());
        }
        response.getWriter().print(gson.toJson(result));
        response.getWriter().flush();
    }

    // ========== 系统管理员：添加房间 ==========
    private void addRoom(HttpServletRequest request, HttpServletResponse response,
                         Map<String, Object> result) throws IOException {
        // [MODIFIED] 增加 communityId 字段处理
        try {
            House house = new House();
            house.setHouseNo(request.getParameter("houseNo"));
            house.setBuildingNo(request.getParameter("buildingNo"));
            house.setUnitNo(request.getParameter("unitNo"));
            house.setRoomNo(request.getParameter("roomNo"));
            house.setAddress(request.getParameter("address"));

            String areaStr = request.getParameter("area");
            if (areaStr != null && !areaStr.isEmpty()) {
                house.setArea(Double.parseDouble(areaStr));
            }

            house.setHouseType(request.getParameter("houseType"));
            house.setDirection(request.getParameter("direction"));
            house.setStatus(request.getParameter("status"));

            String monthlyFeeStr = request.getParameter("monthlyFee");
            house.setMonthlyFee(monthlyFeeStr != null && !monthlyFeeStr.isEmpty()
                    ? Double.parseDouble(monthlyFeeStr) : 0.00);

            String ownerIdStr = request.getParameter("ownerId");
            if (ownerIdStr != null && !ownerIdStr.isEmpty()) {
                house.setOwnerId(Integer.parseInt(ownerIdStr));
            }

            // [MODIFIED] 获取并设置所属小区ID
            String communityIdStr = request.getParameter("communityId");
            if (communityIdStr != null && !communityIdStr.isEmpty()) {
                house.setCommunityId(Integer.parseInt(communityIdStr));
            }

            if (houseDAO.isHouseNoExist(house.getHouseNo())) {
                result.put("success", false);
                result.put("message", "房屋编号已存在");
                return;
            }

            boolean success = houseDAO.addHouse(house);
            if (success) {
                result.put("success", true);
                result.put("message", "房间添加成功");
                result.put("houseId", house.getId());
            } else {
                result.put("success", false);
                result.put("message", "房间添加失败");
            }

        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "数字格式错误: " + e.getMessage());
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "添加失败: " + e.getMessage());
        }
    }

    // ========== 系统管理员：更新房间 ==========
    private void updateRoom(HttpServletRequest request, HttpServletResponse response,
                            Map<String, Object> result) throws IOException {
        // [MODIFIED] 增加 communityId 字段处理
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            House house = houseDAO.getHouseById(id);
            if (house == null) {
                result.put("success", false);
                result.put("message", "房间不存在");
                return;
            }

            String originalHouseNo = house.getHouseNo();
            String newHouseNo = request.getParameter("houseNo");
            if (!originalHouseNo.equals(newHouseNo) && houseDAO.isHouseNoExist(newHouseNo)) {
                result.put("success", false);
                result.put("message", "房屋编号已存在");
                return;
            }

            house.setHouseNo(newHouseNo);
            house.setBuildingNo(request.getParameter("buildingNo"));
            house.setUnitNo(request.getParameter("unitNo"));
            house.setRoomNo(request.getParameter("roomNo"));
            house.setAddress(request.getParameter("address"));

            String areaStr = request.getParameter("area");
            if (areaStr != null && !areaStr.isEmpty()) {
                house.setArea(Double.parseDouble(areaStr));
            } else {
                house.setArea(null);
            }

            house.setHouseType(request.getParameter("houseType"));
            house.setDirection(request.getParameter("direction"));
            house.setStatus(request.getParameter("status"));

            String monthlyFeeStr = request.getParameter("monthlyFee");
            if (monthlyFeeStr != null && !monthlyFeeStr.isEmpty()) {
                house.setMonthlyFee(Double.parseDouble(monthlyFeeStr));
            }

            String ownerIdStr = request.getParameter("ownerId");
            if (ownerIdStr != null && !ownerIdStr.isEmpty()) {
                house.setOwnerId(Integer.parseInt(ownerIdStr));
            } else {
                house.setOwnerId(null);
            }

            // [MODIFIED] 更新所属小区ID
            String communityIdStr = request.getParameter("communityId");
            if (communityIdStr != null && !communityIdStr.isEmpty()) {
                house.setCommunityId(Integer.parseInt(communityIdStr));
            } // 若未传值，保持原小区不变

            boolean success = houseDAO.updateHouse(house);
            result.put("success", success);
            result.put("message", success ? "房间更新成功" : "房间更新失败");

        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "数字格式错误: " + e.getMessage());
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "更新失败: " + e.getMessage());
        }
    }

    // ========== 系统管理员：删除房间 ==========
    private void deleteRoom(HttpServletRequest request, HttpServletResponse response,
                            Map<String, Object> result) throws IOException {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            boolean success = houseDAO.deleteHouse(id);
            result.put("success", success);
            result.put("message", success ? "房间删除成功" : "房间删除失败");
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "删除失败: " + e.getMessage());
        }
    }

    // ========== 系统管理员：批量删除 ==========
    private void batchDeleteRooms(HttpServletRequest request, HttpServletResponse response,
                                  Map<String, Object> result) throws IOException {
        try {
            String[] ids = request.getParameterValues("ids");
            if (ids == null || ids.length == 0) {
                result.put("success", false);
                result.put("message", "请选择要删除的房间");
                return;
            }
            int successCount = 0;
            for (String idStr : ids) {
                try {
                    int id = Integer.parseInt(idStr.trim());
                    if (houseDAO.deleteHouse(id)) successCount++;
                } catch (NumberFormatException ignored) {}
            }
            if (successCount > 0) {
                result.put("success", true);
                result.put("message", "成功删除 " + successCount + " 个房间");
                result.put("count", successCount);
            } else {
                result.put("success", false);
                result.put("message", "删除失败");
            }
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "批量删除失败: " + e.getMessage());
        }
    }

    // ========== [MODIFIED] 物业管理员：添加房间（自动绑定小区） ==========
    private void managerAddRoom(HttpServletRequest request, HttpServletResponse response,
                                Map<String, Object> result) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            result.put("success", false);
            result.put("message", "登录已过期");
            return;
        }

        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            result.put("success", false);
            result.put("message", "未关联小区，无法添加");
            return;
        }

        try {
            House house = new House();
            house.setCommunityId(communityId);   // 强制绑定当前管理的小区
            house.setHouseNo(request.getParameter("houseNo"));
            house.setBuildingNo(request.getParameter("buildingNo"));
            house.setUnitNo(request.getParameter("unitNo"));
            house.setRoomNo(request.getParameter("roomNo"));
            house.setAddress(request.getParameter("address"));

            String areaStr = request.getParameter("area");
            if (areaStr != null && !areaStr.isEmpty()) {
                house.setArea(Double.parseDouble(areaStr));
            }

            house.setHouseType(request.getParameter("houseType"));
            house.setDirection(request.getParameter("direction"));
            house.setStatus(request.getParameter("status"));

            String monthlyFeeStr = request.getParameter("monthlyFee");
            house.setMonthlyFee(monthlyFeeStr != null && !monthlyFeeStr.isEmpty()
                    ? Double.parseDouble(monthlyFeeStr) : 0.00);

            String ownerIdStr = request.getParameter("ownerId");
            if (ownerIdStr != null && !ownerIdStr.isEmpty()) {
                house.setOwnerId(Integer.parseInt(ownerIdStr));
            }

            if (houseDAO.isHouseNoExistInCommunity(house.getHouseNo(), communityId)) {
                result.put("success", false);
                result.put("message", "该小区内房屋编号已存在");
                return;
            }

            boolean success = houseDAO.addHouse(house);
            if (success) {
                result.put("success", true);
                result.put("message", "房间添加成功");
                result.put("houseId", house.getId());
            } else {
                result.put("success", false);
                result.put("message", "房间添加失败");
            }

        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "数字格式错误: " + e.getMessage());
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "添加失败: " + e.getMessage());
        }
    }

    // ========== [MODIFIED] 物业管理员：更新房间（仅限自己小区） ==========
    private void managerUpdateRoom(HttpServletRequest request, HttpServletResponse response,
                                   Map<String, Object> result) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            result.put("success", false);
            result.put("message", "登录已过期");
            return;
        }

        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            result.put("success", false);
            result.put("message", "未关联小区，无法更新");
            return;
        }

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            House house = houseDAO.getHouseById(id);
            if (house == null) {
                result.put("success", false);
                result.put("message", "房间不存在");
                return;
            }

            // 越权检查：该房间必须属于当前物业管理员管理的小区
            if (house.getCommunityId() == null || !house.getCommunityId().equals(communityId)) {
                result.put("success", false);
                result.put("message", "无权操作该房间");
                return;
            }

            String newHouseNo = request.getParameter("houseNo");
            if (!house.getHouseNo().equals(newHouseNo)
                    && houseDAO.isHouseNoExistInCommunity(newHouseNo, communityId)) {
                result.put("success", false);
                result.put("message", "该小区内房屋编号已存在");
                return;
            }

            house.setHouseNo(newHouseNo);
            house.setBuildingNo(request.getParameter("buildingNo"));
            house.setUnitNo(request.getParameter("unitNo"));
            house.setRoomNo(request.getParameter("roomNo"));
            house.setAddress(request.getParameter("address"));

            String areaStr = request.getParameter("area");
            if (areaStr != null && !areaStr.isEmpty()) {
                house.setArea(Double.parseDouble(areaStr));
            } else {
                house.setArea(null);
            }

            house.setHouseType(request.getParameter("houseType"));
            house.setDirection(request.getParameter("direction"));
            house.setStatus(request.getParameter("status"));

            String monthlyFeeStr = request.getParameter("monthlyFee");
            if (monthlyFeeStr != null && !monthlyFeeStr.isEmpty()) {
                house.setMonthlyFee(Double.parseDouble(monthlyFeeStr));
            }

            String ownerIdStr = request.getParameter("ownerId");
            if (ownerIdStr != null && !ownerIdStr.isEmpty()) {
                house.setOwnerId(Integer.parseInt(ownerIdStr));
            } else {
                house.setOwnerId(null);
            }

            // 小区ID不允许物业管理员修改，保持原值

            boolean success = houseDAO.updateHouse(house);
            result.put("success", success);
            result.put("message", success ? "房间更新成功" : "房间更新失败");

        } catch (NumberFormatException e) {
            result.put("success", false);
            result.put("message", "数字格式错误: " + e.getMessage());
        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "更新失败: " + e.getMessage());
        }
    }

    // ========== [MODIFIED] 物业管理员：删除房间（仅限自己小区） ==========
    private void managerDeleteRoom(HttpServletRequest request, HttpServletResponse response,
                                   Map<String, Object> result) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            result.put("success", false);
            result.put("message", "登录已过期");
            return;
        }

        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            result.put("success", false);
            result.put("message", "未关联小区，无法删除");
            return;
        }

        try {
            int id = Integer.parseInt(request.getParameter("id"));
            House house = houseDAO.getHouseById(id);
            if (house == null) {
                result.put("success", false);
                result.put("message", "房间不存在");
                return;
            }

            if (house.getCommunityId() == null || !house.getCommunityId().equals(communityId)) {
                result.put("success", false);
                result.put("message", "无权删除该房间");
                return;
            }

            boolean success = houseDAO.deleteHouse(id);
            result.put("success", success);
            result.put("message", success ? "房间删除成功" : "房间删除失败");

        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "删除失败: " + e.getMessage());
        }
    }

    // ========== [MODIFIED] 物业管理员：批量删除 ==========
    private void managerBatchDeleteRooms(HttpServletRequest request, HttpServletResponse response,
                                         Map<String, Object> result) throws IOException {

        HttpSession session = request.getSession(false);
        if (session == null) {
            result.put("success", false);
            result.put("message", "登录已过期");
            return;
        }

        Integer communityId = (Integer) session.getAttribute("communityId");
        if (communityId == null) {
            result.put("success", false);
            result.put("message", "未关联小区，无法删除");
            return;
        }

        try {
            String[] ids = request.getParameterValues("ids");
            if (ids == null || ids.length == 0) {
                result.put("success", false);
                result.put("message", "请选择要删除的房间");
                return;
            }

            int successCount = 0;
            for (String idStr : ids) {
                try {
                    int id = Integer.parseInt(idStr.trim());
                    House house = houseDAO.getHouseById(id);
                    if (house != null && house.getCommunityId() != null
                            && house.getCommunityId().equals(communityId)) {
                        if (houseDAO.deleteHouse(id)) successCount++;
                    }
                } catch (NumberFormatException ignored) {}
            }

            if (successCount > 0) {
                result.put("success", true);
                result.put("message", "成功删除 " + successCount + " 个房间");
                result.put("count", successCount);
            } else {
                result.put("success", false);
                result.put("message", "没有可删除的房间");
            }

        } catch (Exception e) {
            result.put("success", false);
            result.put("message", "批量删除失败: " + e.getMessage());
        }
    }
}