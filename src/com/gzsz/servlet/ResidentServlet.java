// ResidentServlet.java
package com.gzsz.servlet;

import com.gzsz.dao.OwnerDAO;
import com.gzsz.dao.impl.OwnerDAOImpl;
import com.gzsz.model.Owner;
import com.gzsz.util.DBUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.*;
import java.nio.file.*;
import java.sql.Connection;
import java.sql.SQLException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet("/ResidentServlet")
@MultipartConfig(
        maxFileSize = 1024 * 1024 * 10,      // 10MB max file size
        maxRequestSize = 1024 * 1024 * 50,   // 50MB max request size
        fileSizeThreshold = 1024 * 1024      // 1MB before writing to disk
)
public class ResidentServlet extends HttpServlet {

    private OwnerDAO ownerDAO;
    private SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd");

    @Override
    public void init() throws ServletException {
        ownerDAO = new OwnerDAOImpl();
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        String action = request.getParameter("action");
        if ("addResident".equals(action)) {
            addResident(request, response);
        } else {
            response.sendRedirect("manager_resident_add.jsp?error=无效的操作");
        }
    }

    private void addResident(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession();
        String username = (String) session.getAttribute("username");
        String createBy = username != null ? username : "system";

        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 开启事务

            // 获取应用根目录
            String appPath = request.getServletContext().getRealPath("");
            String uploadPath = appPath + "uploads";

            // 创建上传目录
            createUploadDirectories(uploadPath);

            // 1. 处理文件上传
            String avatarPath = handleFileUpload(request.getPart("avatar"), uploadPath, "avatar");
            String idCardFrontPath = handleFileUpload(request.getPart("idCardFront"), uploadPath, "idcard_front");
            String idCardBackPath = handleFileUpload(request.getPart("idCardBack"), uploadPath, "idcard_back");
            String propertyCertPath = handleFileUpload(request.getPart("propertyCertificate"), uploadPath, "property");
            String contractFilePath = handleFileUpload(request.getPart("contractFile"), uploadPath, "contract");

            // 2. 收集表单数据
            String name = request.getParameter("ownerName");
            String genderStr = request.getParameter("gender");
            String idCard = request.getParameter("idCard");
            String phone = request.getParameter("phone");
            String email = request.getParameter("email");
            String wechat = request.getParameter("wechat");
            String emergencyContact = request.getParameter("emergencyContact");
            String emergencyPhone = request.getParameter("emergencyPhone");
            String nationality = request.getParameter("nationality");
            String address = request.getParameter("address");
            String maritalStatus = request.getParameter("maritalStatus");
            String education = request.getParameter("education");
            String occupation = request.getParameter("occupation");
            String birthDateStr = request.getParameter("birthDate");

            // 房产信息
            String buildingNo = request.getParameter("buildingNo");
            String unitNo = request.getParameter("unitNo");
            String floorNoStr = request.getParameter("floorNo");
            String roomNo = request.getParameter("roomNo");
            String roomType = request.getParameter("roomType");
            String areaStr = request.getParameter("area");
            String roomStatus = request.getParameter("roomStatus");
            String moveInDateStr = request.getParameter("moveInDate");
            String contractStartDateStr = request.getParameter("contractStartDate");
            String contractEndDateStr = request.getParameter("contractEndDate");
            String ownershipType = request.getParameter("ownershipType");
            String propertyRightNo = request.getParameter("propertyRightNo");
            String remark = request.getParameter("remark");

            // 3. 数据验证
            StringBuilder errors = new StringBuilder();

            if (name == null || name.trim().isEmpty()) {
                errors.append("业主姓名不能为空！<br>");
            }

            if (idCard == null || !isValidIDCard(idCard)) {
                errors.append("请输入有效的18位身份证号！<br>");
            } else if (ownerDAO.isIdCardExist(idCard)) {
                errors.append("该身份证号已登记！<br>");
            }

            if (phone == null || !isValidPhone(phone)) {
                errors.append("请输入有效的11位手机号码！<br>");
            } else if (ownerDAO.isPhoneExist(phone)) {
                errors.append("该手机号已登记！<br>");
            }

            if (buildingNo == null || buildingNo.trim().isEmpty()) {
                errors.append("请选择楼栋号！<br>");
            }

            if (roomNo == null || roomNo.trim().isEmpty()) {
                errors.append("房间号不能为空！<br>");
            } else {
                // 检查房间是否已有人入住
                Owner existingOwner = ownerDAO.getOwnerByRoom(buildingNo, roomNo);
                if (existingOwner != null && existingOwner.getStatus() == 1) {
                    errors.append("该房间（" + buildingNo + "号楼" + roomNo + "）已有业主入住！<br>");
                }
            }

            if (moveInDateStr == null || moveInDateStr.trim().isEmpty()) {
                errors.append("入住日期不能为空！<br>");
            }

            // 验证合同日期
            Date contractStartDate = null;
            Date contractEndDate = null;

            if (contractStartDateStr != null && !contractStartDateStr.trim().isEmpty()) {
                try {
                    contractStartDate = dateFormat.parse(contractStartDateStr);
                } catch (ParseException e) {
                    errors.append("合同开始日期格式不正确！<br>");
                }
            }

            if (contractEndDateStr != null && !contractEndDateStr.trim().isEmpty()) {
                try {
                    contractEndDate = dateFormat.parse(contractEndDateStr);
                } catch (ParseException e) {
                    errors.append("合同结束日期格式不正确！<br>");
                }
            }

            if (contractStartDate != null && contractEndDate != null &&
                    contractStartDate.after(contractEndDate)) {
                errors.append("合同结束日期必须晚于开始日期！<br>");
            }

            if (errors.length() > 0) {
                request.setAttribute("error", errors.toString());
                request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
                return;
            }

            // 4. 创建Owner对象
            Owner owner = new Owner();
            owner.setUserId(0); // 初始值，等待业主注册后关联
            owner.setName(name.trim());
            owner.setGender("男".equals(genderStr) ? 1 : 2);
            owner.setIdCard(idCard.trim());
            owner.setPhone(phone.trim());
            owner.setEmail(email != null ? email.trim() : null);
            owner.setWechat(wechat != null ? wechat.trim() : null);
            owner.setEmergencyContact(emergencyContact != null ? emergencyContact.trim() : null);
            owner.setEmergencyPhone(emergencyPhone != null ? emergencyPhone.trim() : null);
            owner.setNationality(nationality != null ? nationality.trim() : "中国/汉族");
            owner.setAddress(address != null ? address.trim() : null);
            owner.setMaritalStatus(maritalStatus);
            owner.setEducation(education);
            owner.setOccupation(occupation != null ? occupation.trim() : null);

            owner.setBuildingNumber(buildingNo);
            owner.setUnitNo(unitNo);
            if (floorNoStr != null && !floorNoStr.trim().isEmpty()) {
                try {
                    owner.setFloorNo(Integer.parseInt(floorNoStr));
                } catch (NumberFormatException e) {
                    // 保持为null
                }
            }
            owner.setRoomNumber(roomNo.trim());
            owner.setRoomType(roomType);
            if (areaStr != null && !areaStr.trim().isEmpty()) {
                try {
                    owner.setArea(Double.parseDouble(areaStr));
                } catch (NumberFormatException e) {
                    // 保持默认值
                }
            }
            owner.setRoomStatus(roomStatus != null ? roomStatus : "空置");

            try {
                if (moveInDateStr != null && !moveInDateStr.trim().isEmpty()) {
                    owner.setMoveInDate(dateFormat.parse(moveInDateStr));
                    // 将购买日期设置为入住日期
                    owner.setPurchaseDate(dateFormat.parse(moveInDateStr));
                }

                if (contractStartDate != null) {
                    owner.setContractStartDate(contractStartDate);
                }

                if (contractEndDate != null) {
                    owner.setContractEndDate(contractEndDate);
                }

                if (birthDateStr != null && !birthDateStr.trim().isEmpty()) {
                    owner.setBirthDate(dateFormat.parse(birthDateStr));
                    // 计算年龄
                    calculateAge(owner);
                }
            } catch (ParseException e) {
                // 日期解析失败，使用当前日期
                owner.setMoveInDate(new Date());
                owner.setPurchaseDate(new Date());
            }

            owner.setOwnershipType(ownershipType);
            owner.setPropertyRightNo(propertyRightNo != null ? propertyRightNo.trim() : null);
            owner.setRemark(remark != null ? remark.trim() : null);
            owner.setIdCardFront(idCardFrontPath);
            owner.setIdCardBack(idCardBackPath);
            owner.setPropertyCertificate(propertyCertPath);
            owner.setContractFile(contractFilePath);
            owner.setAvatar(avatarPath);
            owner.setCreateBy(createBy);
            owner.setLastUpdateBy(createBy);
            owner.setIdCardVerified(0); // 未验证
            owner.setStatus(1); // 正常状态

            // 5. 保存到数据库
            boolean success = ownerDAO.addOwner(owner);

            if (success) {
                conn.commit(); // 提交事务

                // 重定向到业主列表，显示成功消息
                String successMsg = "业主" + name + "入住信息已成功提交！";
                successMsg += "业主可使用手机号：" + phone + " 和身份证号进行注册。";
                response.sendRedirect("manager_owner_list.jsp?success=" +
                        java.net.URLEncoder.encode(successMsg, "UTF-8"));
            } else {
                conn.rollback(); // 回滚事务
                request.setAttribute("error", "保存数据失败，请稍后重试！");
                request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
            }

        } catch (Exception e) {
            e.printStackTrace();
            try {
                if (conn != null) {
                    conn.rollback();
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }

            request.setAttribute("error", "系统错误：" + e.getMessage());
            request.getRequestDispatcher("manager_resident_add.jsp").forward(request, response);
        } finally {
            try {
                if (conn != null) {
                    conn.setAutoCommit(true);
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }

    /**
     * 处理文件上传
     */
    private String handleFileUpload(Part part, String uploadPath, String type) throws IOException {
        if (part == null || part.getSize() == 0) {
            return null;
        }

        String fileName = getFileName(part);
        if (fileName == null || fileName.isEmpty()) {
            return null;
        }

        // 生成唯一文件名
        String fileExt = getFileExtension(fileName);
        String uniqueFileName = type + "_" + System.currentTimeMillis() + fileExt;

        // 创建子目录
        String typePath = uploadPath + File.separator + type;
        Files.createDirectories(Paths.get(typePath));

        // 保存文件
        Path filePath = Paths.get(typePath, uniqueFileName);
        try (InputStream input = part.getInputStream()) {
            Files.copy(input, filePath, StandardCopyOption.REPLACE_EXISTING);
        }

        // 返回相对路径
        return "uploads/" + type + "/" + uniqueFileName;
    }

    /**
     * 创建上传目录
     */
    private void createUploadDirectories(String uploadPath) throws IOException {
        String[] dirs = {"avatar", "idcard_front", "idcard_back", "property", "contract"};

        for (String dir : dirs) {
            Path dirPath = Paths.get(uploadPath, dir);
            if (!Files.exists(dirPath)) {
                Files.createDirectories(dirPath);
            }
        }
    }

    /**
     * 获取文件名
     */
    private String getFileName(Part part) {
        String contentDisposition = part.getHeader("content-disposition");
        String[] items = contentDisposition.split(";");
        for (String item : items) {
            if (item.trim().startsWith("filename")) {
                String fileName = item.substring(item.indexOf("=") + 2, item.length() - 1);
                return fileName.substring(fileName.lastIndexOf("\\") + 1);
            }
        }
        return null;
    }

    /**
     * 获取文件扩展名
     */
    private String getFileExtension(String fileName) {
        int dotIndex = fileName.lastIndexOf(".");
        if (dotIndex > 0 && dotIndex < fileName.length() - 1) {
            return fileName.substring(dotIndex);
        }
        return "";
    }

    /**
     * 验证身份证号
     */
    private boolean isValidIDCard(String idCard) {
        if (idCard == null) return false;
        idCard = idCard.trim().toUpperCase();
        // 简单验证：18位，最后一位可以是数字或X
        return idCard.matches("\\d{17}[\\dX]");
    }

    /**
     * 验证手机号
     */
    private boolean isValidPhone(String phone) {
        if (phone == null) return false;
        return phone.matches("1[3-9]\\d{9}");
    }

    /**
     * 计算年龄
     */
    private void calculateAge(Owner owner) {
        if (owner.getBirthDate() == null) return;

        Date birthDate = owner.getBirthDate();
        Date now = new Date();

        long ageInMillis = now.getTime() - birthDate.getTime();
        int age = (int) (ageInMillis / (1000L * 60 * 60 * 24 * 365));

        if (age > 0) {
            owner.setAge(age);
        }
    }
}