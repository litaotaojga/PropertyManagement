<%@ include file="public_manager_header_new.jsp"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<%@ page import="com.gzsz.model.House" %>
<%@ page import="com.gzsz.model.RoomImage" %>
<%@ page import="com.gzsz.util.DBUtil" %>
<%
    // 头部已包含登录验证和角色验证，此处无需重复

    String idParam = request.getParameter("id");
    if (idParam == null || idParam.isEmpty()) {
        response.sendRedirect("manager_room_manage.jsp");
        return;
    }
    int houseId = Integer.parseInt(idParam);

    // 查询房间基本信息（需检查该房间是否属于当前管理员的小区）
    // 实际开发中应加上 communityId 过滤，此处为示例
    House house = null;
    String houseSql = "SELECT * FROM houses WHERE id = ?";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(houseSql)) {
        ps.setInt(1, houseId);
        ResultSet rs = ps.executeQuery();
        if (rs.next()) {
            house = new House();
            house.setId(rs.getInt("id"));
            house.setHouseNo(rs.getString("house_no"));
            house.setBuildingNo(rs.getString("building_no"));
            house.setUnitNo(rs.getString("unit_no"));
            house.setRoomNo(rs.getString("room_no"));
            house.setAddress(rs.getString("address"));
            java.math.BigDecimal areaBD = rs.getBigDecimal("area");
            if (areaBD != null) house.setArea(areaBD.doubleValue());
            house.setHouseType(rs.getString("house_type"));
            house.setDirection(rs.getString("direction"));
            house.setStatus(rs.getString("status"));
            java.math.BigDecimal feeBD = rs.getBigDecimal("monthly_fee");
            if (feeBD != null) house.setMonthlyFee(feeBD.doubleValue());
            int ownerId = rs.getInt("owner_id");
            house.setOwnerId(rs.wasNull() ? 0 : ownerId);
            house.setCommunityId(rs.getInt("community_id"));
            house.setCreateTime(rs.getTimestamp("create_time"));
            house.setUpdateTime(rs.getTimestamp("update_time"));
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }

    if (house == null) {
        response.sendRedirect("manager_room_manage.jsp");
        return;
    }

    // 查询图片列表
    List<RoomImage> imageList = new ArrayList<>();
    String imgSql = "SELECT * FROM room_images WHERE house_id = ? ORDER BY is_primary DESC, sort_order ASC";
    try (Connection conn = DBUtil.getConnection();
         PreparedStatement ps = conn.prepareStatement(imgSql)) {
        ps.setInt(1, houseId);
        ResultSet rs = ps.executeQuery();
        while (rs.next()) {
            RoomImage img = new RoomImage();
            img.setId(rs.getInt("id"));
            img.setHouseId(rs.getInt("house_id"));
            img.setImageUrl(rs.getString("image_url"));
            img.setPrimary(rs.getInt("is_primary") == 1);
            img.setSortOrder(rs.getInt("sort_order"));
            img.setUploadTime(rs.getTimestamp("upload_time"));
            imageList.add(img);
        }
    } catch (SQLException e) {
        e.printStackTrace();
    }
%>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>房间详情 - <%= house.getHouseNo() %></h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="manager_room_manage.jsp" class="btn btn-secondary">
                <i class="bx bx-arrow-back"></i> 返回列表
            </a>
            <a href="manager_room_edit.jsp?id=<%= house.getId() %>" class="btn btn-primary">
                <i class="bx bx-edit"></i> 编辑
            </a>
        </div>
    </div>

    <div class="card">
        <div class="card-body">
            <table class="table table-bordered" style="width: 100%;">
                <tr><th style="width:150px;">房屋编号</th><td><%= house.getHouseNo() %></td></tr>
                <tr><th>楼栋号</th><td><%= house.getBuildingNo() %></td></tr>
                <tr><th>单元号</th><td><%= house.getUnitNo() != null ? house.getUnitNo() : "" %></td></tr>
                <tr><th>房间号</th><td><%= house.getRoomNo() %></td></tr>
                <tr><th>详细地址</th><td><%= house.getAddress() %></td></tr>
                <tr><th>面积(㎡)</th><td><%= house.getArea() != null ? house.getArea() : "" %></td></tr>
                <tr><th>户型</th><td><%= house.getHouseType() != null ? house.getHouseType() : "" %></td></tr>
                <tr><th>朝向</th><td><%= house.getDirection() != null ? house.getDirection() : "" %></td></tr>
                <tr><th>状态</th><td>
                    <%
                        String statusText = "";
                        switch(house.getStatus()) {
                            case "vacant": statusText = "空置"; break;
                            case "occupied": statusText = "已入住"; break;
                            case "rented": statusText = "出租"; break;
                            case "for_sale": statusText = "出售中"; break;
                            default: statusText = house.getStatus();
                        }
                    %>
                    <%= statusText %>
                </td></tr>
                <tr><th>月管理费</th><td>¥<%= house.getMonthlyFee() != null ? String.format("%.2f", house.getMonthlyFee()) : "0.00" %></td></tr>
                <tr><th>业主ID</th><td><%= house.getOwnerId() > 0 ? house.getOwnerId() : "无" %></td></tr>
                <tr><th>创建时间</th><td><%= house.getCreateTime() != null ? house.getCreateTime() : "" %></td></tr>
                <tr><th>最后更新</th><td><%= house.getUpdateTime() != null ? house.getUpdateTime() : "" %></td></tr>
            </table>

            <!-- 房间图片区域 -->
            <div class="mt-4">
                <h5>房间图片</h5>
                <div class="image-gallery" style="display: flex; flex-wrap: wrap; gap: 15px;">
                    <% if (imageList.isEmpty()) { %>
                    <p class="text-muted">暂无图片</p>
                    <% } else {
                        for (RoomImage img : imageList) { %>
                    <div style="width:150px; border:1px solid #ddd; border-radius:5px; padding:5px; text-align:center;">
                        <img src="<%= img.getImageUrl() %>" alt="房间图片" style="width:100%; height:120px; object-fit:cover;" onerror="this.src='./assets/images/no-image.png'">
                        <div class="mt-2">
                            <% if (img.isPrimary()) { %>
                            <span style="background-color:#28a745; color:white; font-size:12px; padding:2px 8px; border-radius:10px;">主图</span>
                            <% } %>
                        </div>
                    </div>
                    <% } } %>
                </div>
                <div class="mt-3">
                    <button class="btn btn-sm btn-outline-primary" id="uploadBtn">
                        <i class="bx bx-upload"></i> 上传新图片
                    </button>
                    </button>
                </div>
            </div>
        </div>
    </div>
</div>
<!-- 添加上传图片的隐藏表单和模态框 -->
<input type="file" id="fileUpload" accept="image/*" style="display:none;">
<div id="uploadStatus" style="display:none; position:fixed; top:10px; right:10px; z-index:9999; background:#fff; padding:10px; border:1px solid #ccc; border-radius:5px;"></div>

<script>
    $(document).ready(function() {
        $('#uploadBtn').click(function() {
            $('#fileUpload').click();
        });

        $('#fileUpload').change(function() {
            var files = this.files;
            if (files.length === 0) return;

            $('#uploadStatus').html('正在上传...').show();

            var formData = new FormData();
            formData.append('houseId', <%= houseId %>);
            formData.append('file', files[0]);

            $.ajax({
                url: '${pageContext.request.contextPath}/uploadRoomImage',
                type: 'POST',
                data: formData,
                processData: false,
                contentType: false,
                dataType: 'json',
                success: function(res) {
                    if (res.success) {
                        $('#uploadStatus').html('上传成功，刷新页面...').show();
                        location.reload();
                    } else {
                        $('#uploadStatus').html('上传失败：' + res.message).css('background-color', '#f8d7da').show();
                        setTimeout(function() { $('#uploadStatus').fadeOut(); }, 3000);
                    }
                },
                error: function() {
                    $('#uploadStatus').html('网络错误，请重试').css('background-color', '#f8d7da').show();
                    setTimeout(function() { $('#uploadStatus').fadeOut(); }, 3000);
                }
            });

            $('#fileUpload').val('');
        });
    });
</script>

<%@ include file="public_manager_footer.jsp"%>