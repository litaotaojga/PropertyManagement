<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    request.setCharacterEncoding("UTF-8");
    String userIdStr = request.getParameter("userId");
    String phone = request.getParameter("phone");

    response.setContentType("application/json");
    StringBuilder json = new StringBuilder();

    if (userIdStr == null || userIdStr.isEmpty() || phone == null) {
        json.append("{\"success\":false,\"message\":\"参数不完整\"}");
    } else {
        try {
            int userId = Integer.parseInt(userIdStr);
            // 更新用户电话（需要先在DBUtil中添加方法）
            int rows = DBUtil.updateUserPhone(userId, phone);
            if (rows > 0) {
                // 更新 session 中的电话
                session.setAttribute("phone", phone);
                json.append("{\"success\":true,\"message\":\"更新成功\"}");
            } else {
                json.append("{\"success\":false,\"message\":\"更新失败，用户不存在或未修改\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            json.append("{\"success\":false,\"message\":\"服务器错误\"}");
        }
    }
    out.print(json.toString());
%>