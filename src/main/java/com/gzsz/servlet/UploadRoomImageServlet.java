package com.gzsz.servlet;

import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.UUID;

@WebServlet("/uploadRoomImage")
@MultipartConfig(
        fileSizeThreshold = 1024 * 1024,   // 1 MB
        maxFileSize = 1024 * 1024 * 10,    // 10 MB
        maxRequestSize = 1024 * 1024 * 50  // 50 MB
)
public class UploadRoomImageServlet extends HttpServlet {

    private static final String UPLOAD_DIR = "uploads/rooms";

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        // 检查登录（可选，但建议）
        if (request.getSession().getAttribute("username") == null) {
            response.getWriter().write("{\"success\":false,\"message\":\"请先登录\"}");
            return;
        }

        String houseIdStr = request.getParameter("houseId");
        if (houseIdStr == null || houseIdStr.isEmpty()) {
            response.getWriter().write("{\"success\":false,\"message\":\"缺少房屋ID\"}");
            return;
        }
        int houseId = Integer.parseInt(houseIdStr);

        // 获取上传的文件
        Part filePart = request.getPart("file");
        if (filePart == null || filePart.getSize() == 0) {
            response.getWriter().write("{\"success\":false,\"message\":\"请选择要上传的图片\"}");
            return;
        }

        // 检查文件类型
        String contentType = filePart.getContentType();
        if (contentType == null || !contentType.startsWith("image/")) {
            response.getWriter().write("{\"success\":false,\"message\":\"只能上传图片文件\"}");
            return;
        }

        // 获取原文件名
        String submittedFileName = filePart.getSubmittedFileName();
        String fileExtension = "";
        if (submittedFileName != null && submittedFileName.contains(".")) {
            fileExtension = submittedFileName.substring(submittedFileName.lastIndexOf("."));
        }

        // 生成唯一文件名
        String newFileName = UUID.randomUUID().toString() + fileExtension;

        // 构建保存路径：例如 /uploads/rooms/2026/03/
        SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM");
        String datePath = sdf.format(new Date());
        String uploadPath = getServletContext().getRealPath("") + File.separator + UPLOAD_DIR + File.separator + datePath;
        File uploadDir = new File(uploadPath);
        if (!uploadDir.exists()) {
            uploadDir.mkdirs();
        }

        // 保存文件
        String filePath = uploadPath + File.separator + newFileName;
        filePart.write(filePath);

        // 生成访问URL（相对路径，从应用上下文开始）
        String imageUrl = request.getContextPath() + "/" + UPLOAD_DIR + "/" + datePath + "/" + newFileName;

        // 插入数据库
        boolean success = insertRoomImage(houseId, imageUrl);
        if (success) {
            response.getWriter().write("{\"success\":true,\"message\":\"上传成功\",\"imageUrl\":\"" + imageUrl + "\"}");
        } else {
            // 如果数据库插入失败，删除已保存的文件
            new File(filePath).delete();
            response.getWriter().write("{\"success\":false,\"message\":\"数据库保存失败\"}");
        }
    }

    private boolean insertRoomImage(int houseId, String imageUrl) {
        // 获取当前最大排序号
        String maxSortSql = "SELECT COALESCE(MAX(sort_order), 0) FROM room_images WHERE house_id = ?";
        int maxSort = 0;
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(maxSortSql)) {
            ps.setInt(1, houseId);
            ResultSet rs = ps.executeQuery();
            if (rs.next()) {
                maxSort = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }

        String sql = "INSERT INTO room_images (house_id, image_url, is_primary, sort_order) VALUES (?, ?, 0, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setInt(1, houseId);
            ps.setString(2, imageUrl);
            ps.setInt(3, maxSort + 1);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }
}