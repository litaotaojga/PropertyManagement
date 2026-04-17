<%@ page import="com.gzsz.util.DBUtil" %>
<%@ page import="java.sql.*" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<html>
<head>
    <title>业主信息列表</title>
    <style>
        table {
            border-collapse: collapse;
            width: 100%;
            margin: 20px 0;
        }
        th, td {
            border: 1px solid #ddd;
            padding: 8px;
            text-align: left;
        }
        th {
            background-color: #4CAF50;
            color: white;
        }
        tr:nth-child(even) {
            background-color: #f2f2f2;
        }
        .error {
            color: red;
            padding: 10px;
            border: 1px solid red;
            background-color: #ffe6e6;
        }
    </style>
</head>
<body>
<h2>业主信息列表</h2>

<%
    Connection conn = null;
    Statement stmt = null;
    ResultSet rs = null;

    try {
        // 使用 DBUtil 获取数据库连接
        conn = DBUtil.getConnection();
        stmt = conn.createStatement();

        // 检查 owner 表是否存在
        ResultSet tableCheck = conn.getMetaData().getTables(null, null, "owner", null);
        if (!tableCheck.next()) {
            out.println("<div class='error'>");
            out.println("<p>错误：owner 表不存在！</p>");
            out.println("<p>请先创建 owner 表：</p>");
            out.println("<pre>");
            out.println("CREATE TABLE owner (");
            out.println("    id INT PRIMARY KEY AUTO_INCREMENT,");
            out.println("    name VARCHAR(50) NOT NULL,");
            out.println("    phone VARCHAR(20),");
            out.println("    address VARCHAR(200),");
            out.println("    status TINYINT DEFAULT 1");
            out.println(")");
            out.println("</pre>");
            out.println("<p>或运行 InitDatabase.main() 创建表。</p>");
            out.println("</div>");
            return;
        }
        tableCheck.close();

        // 查询业主信息
        String sql = "SELECT * FROM owner WHERE status = 1 ORDER BY id DESC";
        rs = stmt.executeQuery(sql);

        if (!rs.isBeforeFirst()) {
            out.println("<p>暂无业主信息</p>");
            out.println("<p><a href='javascript:void(0)' onclick='addSampleData()'>添加示例数据</a></p>");
            out.println("<script>");
            out.println("function addSampleData() {");
            out.println("    if(confirm('确定要添加示例数据吗？')) {");
            out.println("        window.location.href = 'add_sample_data.jsp';");
            out.println("    }");
            out.println("}");
            out.println("</script>");
        } else {
            out.println("<table>");
            out.println("<tr>");
            out.println("<th>ID</th>");
            out.println("<th>姓名</th>");
            out.println("<th>电话</th>");
            out.println("<th>地址</th>");
            out.println("<th>房间号</th>");
            out.println("<th>楼栋号</th>");
            out.println("<th>面积</th>");
            out.println("<th>操作</th>");
            out.println("</tr>");

            while (rs.next()) {
                out.println("<tr>");
                out.println("<td>" + rs.getInt("id") + "</td>");
                out.println("<td>" + (rs.getString("name") != null ? rs.getString("name") : "") + "</td>");
                out.println("<td>" + (rs.getString("phone") != null ? rs.getString("phone") : "") + "</td>");
                out.println("<td>" + (rs.getString("address") != null ? rs.getString("address") : "") + "</td>");
                out.println("<td>" + (rs.getString("room_number") != null ? rs.getString("room_number") : "") + "</td>");
                out.println("<td>" + (rs.getString("building_number") != null ? rs.getString("building_number") : "") + "</td>");
                out.println("<td>" + (rs.getObject("area") != null ? rs.getBigDecimal("area") + "㎡" : "") + "</td>");
                out.println("<td>");
                out.println("<a href='edit_owner.jsp?id=" + rs.getInt("id") + "'>编辑</a> | ");
                out.println("<a href='delete_owner.jsp?id=" + rs.getInt("id") + "' onclick='return confirm(\"确定删除吗？\")'>删除</a>");
                out.println("</td>");
                out.println("</tr>");
            }

            out.println("</table>");
        }

    } catch (Exception e) {
        out.println("<div class='error'>");
        out.println("<p>数据库错误: " + e.getMessage() + "</p>");
        out.println("<p>详细错误信息请查看服务器日志。</p>");
        out.println("</div>");
        e.printStackTrace();
    } finally {
        // 使用 DBUtil 关闭资源
        DBUtil.close(rs, stmt, conn);
    }
%>

<hr>
<p>
    <a href="add_owner.jsp">添加新业主</a> |
    <a href="index.jsp">返回首页</a>
</p>
</body>
</html>