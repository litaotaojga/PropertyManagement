<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, java.sql.*, com.gzsz.util.DBUtil" %>
<%@ include file="public_resident_header.jsp" %>

<%
    // 获取当前登录用户ID
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        String sessionUsername = (String) session.getAttribute("username");
        if (sessionUsername != null) {
            Map<String, Object> userInfo = DBUtil.getUserInfo(sessionUsername);
            if (userInfo != null) {
                userId = (Integer) userInfo.get("id");
                session.setAttribute("userId", userId);
            }
        }
    }

    // 处理表单提交
    String message = null;
    String messageType = null;
    if ("POST".equalsIgnoreCase(request.getMethod())) {
        request.setCharacterEncoding("UTF-8");
        String roomIdStr = request.getParameter("roomId");
        String guestName = request.getParameter("guestName");
        String guestPhone = request.getParameter("guestPhone");
        String checkInDate = request.getParameter("checkInDate");
        String checkOutDate = request.getParameter("checkOutDate");
        String guestsStr = request.getParameter("guests");
        String remarks = request.getParameter("remarks");

        if (roomIdStr != null && guestName != null && !guestName.trim().isEmpty() &&
                checkInDate != null && !checkInDate.isEmpty() &&
                checkOutDate != null && !checkOutDate.isEmpty()) {
            try {
                int roomId = Integer.parseInt(roomIdStr);
                int guests = (guestsStr != null && !guestsStr.isEmpty()) ? Integer.parseInt(guestsStr) : 1;

                String sql = "INSERT INTO reservation (user_id, room_id, guest_name, guest_phone, check_in_date, check_out_date, guests, status, create_time, remarks) VALUES (?, ?, ?, ?, ?, ?, ?, 'pending', NOW(), ?)";
                int result = DBUtil.executeUpdate(sql, userId, roomId, guestName, guestPhone, checkInDate, checkOutDate, guests, remarks);
                if (result > 0) {
                    message = "预定提交成功，等待物业确认！";
                    messageType = "success";
                } else {
                    message = "提交失败，请稍后重试。";
                    messageType = "danger";
                }
            } catch (Exception e) {
                e.printStackTrace();
                message = "系统错误：" + e.getMessage();
                messageType = "danger";
            }
        } else {
            message = "请填写完整信息（带*为必填项）。";
            messageType = "warning";
        }
    }

    // 获取当前用户拥有的房间列表
    List<Map<String, Object>> roomList = new ArrayList<>();
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    if (userId != null) {
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT h.id, h.room_no, h.address, c.community_name " +
                    "FROM houses h " +
                    "LEFT JOIN community c ON h.community_id = c.id " +
                    "LEFT JOIN owner o ON h.owner_id = o.id " +
                    "WHERE o.user_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            ResultSetMetaData meta = rs.getMetaData();
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                for (int i = 1; i <= meta.getColumnCount(); i++) {
                    row.put(meta.getColumnName(i), rs.getObject(i));
                }
                roomList.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }

    // 查询当前用户的预定记录
    List<Map<String, Object>> historyList = new ArrayList<>();
    if (userId != null) {
        conn = null;
        pstmt = null;
        rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT r.*, h.room_no, c.community_name " +
                    "FROM reservation r " +
                    "LEFT JOIN houses h ON r.room_id = h.id " +
                    "LEFT JOIN community c ON h.community_id = c.id " +
                    "WHERE r.user_id = ? " +
                    "ORDER BY r.create_time DESC LIMIT 5";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            ResultSetMetaData meta = rs.getMetaData();
            while (rs.next()) {
                Map<String, Object> row = new HashMap<>();
                for (int i = 1; i <= meta.getColumnCount(); i++) {
                    row.put(meta.getColumnName(i), rs.getObject(i));
                }
                historyList.add(row);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        } finally {
            DBUtil.close(rs, pstmt, conn);
        }
    }
%>

<div class="container-fluid">
    <!-- 页面标题区域 -->
    <div class="row mb-4">
        <div class="col-12">
            <div class="d-flex align-items-center">
                <div class="me-3">
                    <i class='bx bx-user-plus' style="font-size: 2.5rem; color: #0d6efd;"></i>
                </div>
                <div>
                    <h3 class="mb-1">访客预约</h3>
                    <p class="text-muted mb-0">填写访客信息，提交后物业将进行确认</p>
                </div>
            </div>
        </div>
    </div>

    <!-- 消息提示 -->
    <% if (message != null) { %>
    <div class="row">
        <div class="col-12">
            <div class="alert alert-<%= messageType %> alert-dismissible fade show" role="alert">
                <i class='bx <%= messageType.equals("success") ? "bx-check-circle" : "bx-error-circle" %> me-2'></i>
                <%= message %>
                <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
            </div>
        </div>
    </div>
    <% } %>

    <div class="row">
        <!-- 左侧：预约表单 -->
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white py-3">
                    <h5 class="mb-0">
                        <i class='bx bx-edit-alt me-2 text-primary'></i>访客信息登记
                    </h5>
                </div>
                <div class="card-body">
                    <form method="post" action="resident_visitor.jsp" class="row g-4">
                        <!-- 房间选择 -->
                        <div class="col-12">
                            <label for="roomId" class="form-label fw-semibold">选择房间 <span class="text-danger">*</span></label>
                            <select class="form-select" id="roomId" name="roomId" required>
                                <option value="">-- 请选择房间 --</option>
                                <% for (Map<String, Object> room : roomList) { %>
                                <option value="<%= room.get("id") %>">
                                    <%= room.get("community_name") %> - <%= room.get("room_no") %> (<%= room.get("address") %>)
                                </option>
                                <% } %>
                            </select>
                            <% if (roomList.isEmpty()) { %>
                            <div class="form-text text-danger">
                                <i class='bx bx-error-circle'></i> 您名下暂无房间，请联系物业添加。
                            </div>
                            <% } %>
                        </div>

                        <!-- 访客姓名 + 电话 -->
                        <div class="col-md-6">
                            <label for="guestName" class="form-label fw-semibold">访客姓名 <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-user'></i></span>
                                <input type="text" class="form-control" id="guestName" name="guestName" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <label for="guestPhone" class="form-label fw-semibold">访客电话</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-phone'></i></span>
                                <input type="text" class="form-control" id="guestPhone" name="guestPhone">
                            </div>
                        </div>

                        <!-- 访问日期 -->
                        <div class="col-md-6">
                            <label for="checkInDate" class="form-label fw-semibold">访问起始日期 <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-calendar'></i></span>
                                <input type="date" class="form-control" id="checkInDate" name="checkInDate" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <label for="checkOutDate" class="form-label fw-semibold">访问结束日期 <span class="text-danger">*</span></label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-calendar'></i></span>
                                <input type="date" class="form-control" id="checkOutDate" name="checkOutDate" required>
                            </div>
                        </div>

                        <!-- 人数 -->
                        <div class="col-md-6">
                            <label for="guests" class="form-label fw-semibold">人数</label>
                            <div class="input-group">
                                <span class="input-group-text bg-light"><i class='bx bx-group'></i></span>
                                <input type="number" class="form-control" id="guests" name="guests" value="1" min="1">
                            </div>
                        </div>

                        <!-- 备注 -->
                        <div class="col-12">
                            <label for="remarks" class="form-label fw-semibold">备注</label>
                            <textarea class="form-control" id="remarks" name="remarks" rows="3" placeholder="其他说明..."></textarea>
                        </div>

                        <!-- 提交按钮 -->
                        <div class="col-12">
                            <button type="submit" class="btn btn-primary px-4">
                                <i class='bx bx-send me-2'></i>提交申请
                            </button>
                            <button type="reset" class="btn btn-outline-secondary px-4 ms-2">
                                <i class='bx bx-reset me-2'></i>重置
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- 右侧：我的预定记录 -->
        <div class="col-lg-5">
            <div class="card border-0 shadow-sm h-100">
                <div class="card-header bg-white py-3">
                    <h5 class="mb-0">
                        <i class='bx bx-history me-2 text-primary'></i>我的预定记录
                    </h5>
                </div>
                <div class="card-body p-0">
                    <div class="list-group list-group-flush">
                        <% if (historyList.isEmpty()) { %>
                        <div class="text-center py-5">
                            <i class='bx bx-calendar-x' style="font-size: 3rem; color: #ccc;"></i>
                            <p class="text-muted mt-3">暂无预定记录</p>
                        </div>
                        <% } else { %>
                        <% for (Map<String, Object> record : historyList) {
                            String status = (String) record.get("status");
                            String badgeClass = "";
                            String statusText = "";
                            switch (status) {
                                case "pending": badgeClass = "bg-warning text-dark"; statusText = "待处理"; break;
                                case "confirmed": badgeClass = "bg-success"; statusText = "已确认"; break;
                                case "cancelled": badgeClass = "bg-secondary"; statusText = "已取消"; break;
                                case "completed": badgeClass = "bg-info"; statusText = "已完成"; break;
                                default: badgeClass = "bg-light text-dark"; statusText = status;
                            }
                        %>
                        <div class="list-group-item p-3">
                            <div class="d-flex justify-content-between align-items-start mb-2">
                                <div>
                                    <span class="fw-semibold"><%= record.get("community_name") %> - <%= record.get("room_no") %></span>
                                    <span class="badge <%= badgeClass %> ms-2"><%= statusText %></span>
                                </div>
                                <small class="text-muted"><%= record.get("create_time") %></small>
                            </div>
                            <div class="small text-muted">
                                <i class='bx bx-user me-1'></i><%= record.get("guest_name") != null ? record.get("guest_name") : "-" %>
                                <span class="mx-2">|</span>
                                <i class='bx bx-calendar me-1'></i><%= record.get("check_in_date") %> 至 <%= record.get("check_out_date") %>
                            </div>
                        </div>
                        <% } %>
                        <% } %>
                    </div>
                </div>
                <div class="card-footer bg-white text-end py-3">
                    <a href="resident_visitor_history.jsp" class="btn btn-sm btn-outline-primary">
                        查看全部 <i class='bx bx-right-arrow-alt ms-1'></i>
                    </a>
                </div>
            </div>
        </div>
    </div>

    <!-- 温馨提示卡片 -->
    <div class="row mt-4">
        <div class="col-12">
            <div class="card bg-light border-0">
                <div class="card-body py-3">
                    <div class="d-flex align-items-center">
                        <i class='bx bx-info-circle text-primary fs-4 me-3'></i>
                        <div class="small text-muted">
                            <strong>温馨提示：</strong> 访客预约需提前1天申请，物业确认后访客方可进入小区。请如实填写信息。
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<%@ include file="public_resident_footer.jsp" %>