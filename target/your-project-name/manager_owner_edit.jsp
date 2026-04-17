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
        String sql = "SELECT * FROM owner WHERE id = ?";
        pstmt = conn.prepareStatement(sql);
        pstmt.setInt(1, ownerId);
        rs = pstmt.executeQuery();
        if (rs.next()) {
            owner = new HashMap<>();
            owner.put("id", rs.getInt("id"));
            owner.put("userId", rs.getInt("user_id"));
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
%>
<%@ include file="public_manager_header_new.jsp" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>编辑业主信息</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="manager_owner_view.jsp?id=<%= ownerId %>" class="btn btn-info">查看详情</a>
            <a href="manager_owner_list.jsp" class="btn btn-secondary">返回列表</a>
        </div>
    </div>

    <form action="ManagerOwnerServlet" method="post" class="needs-validation" novalidate>
        <input type="hidden" name="action" value="updateOwner">
        <input type="hidden" name="id" value="<%= ownerId %>">

        <div class="card">
            <div class="card-header">基本信息</div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label required-field">业主姓名</label>
                        <input type="text" class="form-control" name="name" value="<%= owner.get("name") %>" required>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label required-field">性别</label>
                        <select class="form-select" name="gender" required>
                            <option value="1" <%= (Integer)owner.get("gender") == 1 ? "selected" : "" %>>男</option>
                            <option value="2" <%= (Integer)owner.get("gender") == 2 ? "selected" : "" %>>女</option>
                            <option value="0" <%= (Integer)owner.get("gender") == 0 ? "selected" : "" %>>未知</option>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label required-field">身份证号</label>
                        <input type="text" class="form-control" name="idCard" value="<%= owner.get("idCard") %>" required pattern="\d{17}[\dXx]">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">出生日期</label>
                        <input type="date" class="form-control" name="birthDate" value="<%= owner.get("birthDate") != null ? owner.get("birthDate") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label required-field">联系电话</label>
                        <input type="tel" class="form-control" name="phone" value="<%= owner.get("phone") %>" required pattern="1[3-9]\d{9}">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">电子邮箱</label>
                        <input type="email" class="form-control" name="email" value="<%= owner.get("email") != null ? owner.get("email") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">微信号</label>
                        <input type="text" class="form-control" name="wechat" value="<%= owner.get("wechat") != null ? owner.get("wechat") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">国籍/民族</label>
                        <input type="text" class="form-control" name="nationality" value="<%= owner.get("nationality") != null ? owner.get("nationality") : "中国/汉族" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">婚姻状况</label>
                        <select class="form-select" name="maritalStatus">
                            <option value="">请选择</option>
                            <option value="未婚" <%= "未婚".equals(owner.get("maritalStatus")) ? "selected" : "" %>>未婚</option>
                            <option value="已婚" <%= "已婚".equals(owner.get("maritalStatus")) ? "selected" : "" %>>已婚</option>
                            <option value="离异" <%= "离异".equals(owner.get("maritalStatus")) ? "selected" : "" %>>离异</option>
                            <option value="丧偶" <%= "丧偶".equals(owner.get("maritalStatus")) ? "selected" : "" %>>丧偶</option>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">学历</label>
                        <select class="form-select" name="education">
                            <option value="">请选择</option>
                            <option value="初中及以下" <%= "初中及以下".equals(owner.get("education")) ? "selected" : "" %>>初中及以下</option>
                            <option value="高中/中专" <%= "高中/中专".equals(owner.get("education")) ? "selected" : "" %>>高中/中专</option>
                            <option value="大专" <%= "大专".equals(owner.get("education")) ? "selected" : "" %>>大专</option>
                            <option value="本科" <%= "本科".equals(owner.get("education")) ? "selected" : "" %>>本科</option>
                            <option value="硕士" <%= "硕士".equals(owner.get("education")) ? "selected" : "" %>>硕士</option>
                            <option value="博士" <%= "博士".equals(owner.get("education")) ? "selected" : "" %>>博士</option>
                        </select>
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">职业</label>
                        <input type="text" class="form-control" name="occupation" value="<%= owner.get("occupation") != null ? owner.get("occupation") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">紧急联系人</label>
                        <input type="text" class="form-control" name="emergencyContact" value="<%= owner.get("emergencyContact") != null ? owner.get("emergencyContact") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">紧急联系电话</label>
                        <input type="tel" class="form-control" name="emergencyPhone" value="<%= owner.get("emergencyPhone") != null ? owner.get("emergencyPhone") : "" %>">
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">联系地址</label>
                        <input type="text" class="form-control" name="address" value="<%= owner.get("address") != null ? owner.get("address") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">状态</label>
                        <select class="form-select" name="status">
                            <option value="1" <%= (Integer)owner.get("status") == 1 ? "selected" : "" %>>正常</option>
                            <option value="0" <%= (Integer)owner.get("status") == 0 ? "selected" : "" %>>禁用</option>
                        </select>
                    </div>
                </div>
            </div>
        </div>

        <div class="card mt-3">
            <div class="card-header">房产信息</div>
            <div class="card-body">
                <div class="row g-3">
                    <div class="col-md-3">
                        <label class="form-label">楼栋号</label>
                        <input type="text" class="form-control" name="buildingNumber" value="<%= owner.get("buildingNumber") != null ? owner.get("buildingNumber") : "" %>">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">单元号</label>
                        <input type="text" class="form-control" name="unitNo" value="<%= owner.get("unitNo") != null ? owner.get("unitNo") : "" %>">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">楼层</label>
                        <input type="number" class="form-control" name="floorNo" value="<%= owner.get("floorNo") != null && (Integer)owner.get("floorNo") != 0 ? owner.get("floorNo") : "" %>" min="1" max="50">
                    </div>
                    <div class="col-md-3">
                        <label class="form-label">房间号</label>
                        <input type="text" class="form-control" name="roomNumber" value="<%= owner.get("roomNumber") != null ? owner.get("roomNumber") : "" %>">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">房屋类型</label>
                        <select class="form-select" name="roomType">
                            <option value="">请选择</option>
                            <option value="普通住宅" <%= "普通住宅".equals(owner.get("roomType")) ? "selected" : "" %>>普通住宅</option>
                            <option value="公寓" <%= "公寓".equals(owner.get("roomType")) ? "selected" : "" %>>公寓</option>
                            <option value="别墅" <%= "别墅".equals(owner.get("roomType")) ? "selected" : "" %>>别墅</option>
                            <option value="商铺" <%= "商铺".equals(owner.get("roomType")) ? "selected" : "" %>>商铺</option>
                            <option value="写字楼" <%= "写字楼".equals(owner.get("roomType")) ? "selected" : "" %>>写字楼</option>
                            <option value="车位" <%= "车位".equals(owner.get("roomType")) ? "selected" : "" %>>车位</option>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">房屋面积 (m²)</label>
                        <input type="number" class="form-control" name="area" value="<%= owner.get("area") != null && (Double)owner.get("area") > 0 ? owner.get("area") : "" %>" step="0.01" min="0">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">房屋状态</label>
                        <select class="form-select" name="roomStatus">
                            <option value="空置" <%= "空置".equals(owner.get("roomStatus")) ? "selected" : "" %>>空置</option>
                            <option value="已入住" <%= "已入住".equals(owner.get("roomStatus")) ? "selected" : "" %>>已入住</option>
                            <option value="装修中" <%= "装修中".equals(owner.get("roomStatus")) ? "selected" : "" %>>装修中</option>
                            <option value="待售" <%= "待售".equals(owner.get("roomStatus")) ? "selected" : "" %>>待售</option>
                        </select>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">入住日期</label>
                        <input type="date" class="form-control" name="moveInDate" value="<%= owner.get("moveInDate") != null ? owner.get("moveInDate") : "" %>">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">合同开始日期</label>
                        <input type="date" class="form-control" name="contractStartDate" value="<%= owner.get("contractStartDate") != null ? owner.get("contractStartDate") : "" %>">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label">合同结束日期</label>
                        <input type="date" class="form-control" name="contractEndDate" value="<%= owner.get("contractEndDate") != null ? owner.get("contractEndDate") : "" %>">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">产权类型</label>
                        <select class="form-select" name="ownershipType">
                            <option value="">请选择</option>
                            <option value="商品房" <%= "商品房".equals(owner.get("ownershipType")) ? "selected" : "" %>>商品房</option>
                            <option value="房改房" <%= "房改房".equals(owner.get("ownershipType")) ? "selected" : "" %>>房改房</option>
                            <option value="经济适用房" <%= "经济适用房".equals(owner.get("ownershipType")) ? "selected" : "" %>>经济适用房</option>
                            <option value="公租房" <%= "公租房".equals(owner.get("ownershipType")) ? "selected" : "" %>>公租房</option>
                            <option value="廉租房" <%= "廉租房".equals(owner.get("ownershipType")) ? "selected" : "" %>>廉租房</option>
                            <option value="自建房" <%= "自建房".equals(owner.get("ownershipType")) ? "selected" : "" %>>自建房</option>
                        </select>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label">产权证号</label>
                        <input type="text" class="form-control" name="propertyRightNo" value="<%= owner.get("propertyRightNo") != null ? owner.get("propertyRightNo") : "" %>">
                    </div>
                    <div class="col-md-12">
                        <label class="form-label">备注</label>
                        <textarea class="form-control" name="remark" rows="3"><%= owner.get("remark") != null ? owner.get("remark") : "" %></textarea>
                    </div>
                </div>
            </div>
        </div>

        <div class="d-flex justify-content-between mt-3">
            <button type="reset" class="btn btn-secondary">重置</button>
            <div>
                <button type="submit" class="btn btn-primary">保存修改</button>
                <a href="manager_owner_list.jsp" class="btn btn-outline-secondary ms-2">取消</a>
            </div>
        </div>
    </form>
</div>

<%@ include file="public_manager_footer.jsp" %>