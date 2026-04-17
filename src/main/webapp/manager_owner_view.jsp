<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.sql.*, java.util.*, com.gzsz.util.DBUtil" %>
<%
    // 获取业主ID（不再进行权限检查，由公共头部完成）
    String idStr = request.getParameter("id");
    if (idStr == null || idStr.isEmpty()) {
        response.sendRedirect("manager_owner_list.jsp");
        return;
    }
    int ownerId = Integer.parseInt(idStr);

    // 查询业主信息
    Map<String, Object> owner = null;
    Connection conn = null;
    PreparedStatement pstmt = null;
    ResultSet rs = null;
    try {
        conn = DBUtil.getConnection();
        String sql = "SELECT o.*, u.username as user_username FROM owner o LEFT JOIN users u ON o.user_id = u.id WHERE o.id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, ownerId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            owner = new HashMap<>();
            owner.put("id", rs.getInt("id"));
            owner.put("userId", rs.getInt("user_id"));
            owner.put("username", rs.getString("user_username"));
            owner.put("name", rs.getString("name"));
            owner.put("gender", rs.getInt("gender"));
            owner.put("idCard", rs.getString("id_card"));
            owner.put("birthDate", rs.getDate("birth_date"));
            owner.put("phone", rs.getString("phone"));
            owner.put("email", rs.getString("email"));
            owner.put("wechat", rs.getString("wechat"));
            owner.put("emergencyContact", rs.getString("emergency_contact"));
            owner.put("emergencyPhone", rs.getString("emergency_phone"));
            owner.put("nationality", rs.getString("nationality"));
            owner.put("address", rs.getString("address"));
            owner.put("maritalStatus", rs.getString("marital_status"));
            owner.put("education", rs.getString("education"));
            owner.put("occupation", rs.getString("occupation"));
            owner.put("buildingNumber", rs.getString("building_number"));
            owner.put("unitNo", rs.getString("unit_no"));
            owner.put("floorNo", rs.getInt("floor_no"));
            owner.put("roomNumber", rs.getString("room_number"));
            owner.put("roomType", rs.getString("room_type"));
            owner.put("area", rs.getDouble("area"));
            owner.put("roomStatus", rs.getString("room_status"));
            owner.put("moveInDate", rs.getDate("move_in_date"));
            owner.put("contractStartDate", rs.getDate("contract_start_date"));
            owner.put("contractEndDate", rs.getDate("contract_end_date"));
            owner.put("ownershipType", rs.getString("ownership_type"));
            owner.put("propertyRightNo", rs.getString("property_right_no"));
            owner.put("status", rs.getInt("status"));
            owner.put("remark", rs.getString("remark"));
            owner.put("createTime", rs.getTimestamp("create_time"));
            owner.put("updateTime", rs.getTimestamp("update_time"));
        }
    } catch (Exception e) {
        e.printStackTrace();
    } finally {
        DBUtil.close(rs, pstmt, conn);
    }

    if (owner == null) {
        response.sendRedirect("manager_owner_list.jsp");
        return;
    }

    // 性别转换
    String genderText = "";
    int gender = (Integer) owner.get("gender");
    if (gender == 1) genderText = "男";
    else if (gender == 2) genderText = "女";
    else genderText = "未知";

    // 状态转换
    String statusText = "";
    int status = (Integer) owner.get("status");
    if (status == 1) statusText = "正常";
    else statusText = "禁用";
%>
<%@ include file="public_manager_header_new.jsp" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>业主详情</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="manager_owner_edit.jsp?id=<%= ownerId %>" class="btn btn-primary">
                <i class="bx bx-edit"></i> 编辑
            </a>
            <a href="manager_owner_list.jsp" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-header">基本信息</div>
        <div class="card-body">
            <table class="table table-bordered">
                <tr>
                    <th style="width:150px;">业主ID</th>
                    <td><%= owner.get("id") %></td>
                    <th>关联用户ID</th>
                    <td><%= owner.get("userId") %> (<%= owner.get("username") != null ? owner.get("username") : "未关联" %>)</td>
                </tr>
                <tr>
                    <th>姓名</th>
                    <td><%= owner.get("name") %></td>
                    <th>性别</th>
                    <td><%= genderText %></td>
                </tr>
                <tr>
                    <th>身份证号</th>
                    <td><%= owner.get("idCard") %></td>
                    <th>出生日期</th>
                    <td><%= owner.get("birthDate") != null ? owner.get("birthDate") : "" %></td>
                </tr>
                <tr>
                    <th>联系电话</th>
                    <td><%= owner.get("phone") %></td>
                    <th>电子邮箱</th>
                    <td><%= owner.get("email") != null ? owner.get("email") : "" %></td>
                </tr>
                <tr>
                    <th>微信号</th>
                    <td><%= owner.get("wechat") != null ? owner.get("wechat") : "" %></td>
                    <th>国籍/民族</th>
                    <td><%= owner.get("nationality") != null ? owner.get("nationality") : "" %></td>
                </tr>
                <tr>
                    <th>婚姻状况</th>
                    <td><%= owner.get("maritalStatus") != null ? owner.get("maritalStatus") : "" %></td>
                    <th>学历</th>
                    <td><%= owner.get("education") != null ? owner.get("education") : "" %></td>
                </tr>
                <tr>
                    <th>职业</th>
                    <td><%= owner.get("occupation") != null ? owner.get("occupation") : "" %></td>
                    <th>紧急联系人</th>
                    <td><%= owner.get("emergencyContact") != null ? owner.get("emergencyContact") : "" %></td>
                </tr>
                <tr>
                    <th>紧急电话</th>
                    <td><%= owner.get("emergencyPhone") != null ? owner.get("emergencyPhone") : "" %></td>
                    <th>联系地址</th>
                    <td><%= owner.get("address") != null ? owner.get("address") : "" %></td>
                </tr>
                <tr>
                    <th>状态</th>
                    <td><%= statusText %></td>
                    <th>创建时间</th>
                    <td><%= owner.get("createTime") %></td>
                </tr>
                <tr>
                    <th>更新时间</th>
                    <td colspan="3"><%= owner.get("updateTime") %></td>
                </tr>
            </table>
        </div>
    </div>

    <div class="card mt-3">
        <div class="card-header">房产信息</div>
        <div class="card-body">
            <table class="table table-bordered">
                <tr>
                    <th style="width:150px;">楼栋号</th>
                    <td><%= owner.get("buildingNumber") != null ? owner.get("buildingNumber") : "" %></td>
                    <th>单元号</th>
                    <td><%= owner.get("unitNo") != null ? owner.get("unitNo") : "" %></td>
                </tr>
                <tr>
                    <th>楼层</th>
                    <td><%= owner.get("floorNo") != null && (Integer)owner.get("floorNo") != 0 ? owner.get("floorNo") : "" %></td>
                    <th>房间号</th>
                    <td><%= owner.get("roomNumber") != null ? owner.get("roomNumber") : "" %></td>
                </tr>
                <tr>
                    <th>房屋类型</th>
                    <td><%= owner.get("roomType") != null ? owner.get("roomType") : "" %></td>
                    <th>房屋面积</th>
                    <td><%= owner.get("area") != null && (Double)owner.get("area") > 0 ? owner.get("area") + " m²" : "" %></td>
                </tr>
                <tr>
                    <th>房屋状态</th>
                    <td><%= owner.get("roomStatus") != null ? owner.get("roomStatus") : "" %></td>
                    <th>入住日期</th>
                    <td><%= owner.get("moveInDate") != null ? owner.get("moveInDate") : "" %></td>
                </tr>
                <tr>
                    <th>合同开始日期</th>
                    <td><%= owner.get("contractStartDate") != null ? owner.get("contractStartDate") : "" %></td>
                    <th>合同结束日期</th>
                    <td><%= owner.get("contractEndDate") != null ? owner.get("contractEndDate") : "" %></td>
                </tr>
                <tr>
                    <th>产权类型</th>
                    <td><%= owner.get("ownershipType") != null ? owner.get("ownershipType") : "" %></td>
                    <th>产权证号</th>
                    <td><%= owner.get("propertyRightNo") != null ? owner.get("propertyRightNo") : "" %></td>
                </tr>
                <tr>
                    <th>备注</th>
                    <td colspan="3"><%= owner.get("remark") != null ? owner.get("remark") : "" %></td>
                </tr>
            </table>
        </div>
    </div>
</div>

<%@ include file="public_manager_footer.jsp" %>