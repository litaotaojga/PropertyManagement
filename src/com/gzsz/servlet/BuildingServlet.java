package com.gzsz.servlet;

import com.gzsz.bean.Building;
import com.gzsz.dao.BuildingDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

@WebServlet("/BuildingServlet")
public class BuildingServlet extends HttpServlet {
    private BuildingDAO buildingDAO = new BuildingDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("application/json;charset=UTF-8");

        String method = request.getParameter("method");
        PrintWriter out = response.getWriter();
        StringBuilder jsonResponse = new StringBuilder();

        // 检查 method 参数，避免空指针异常
        if (method == null || method.trim().isEmpty()) {
            jsonResponse.append("{\"success\":false,\"message\":\"缺少 method 参数\"}");
            out.print(jsonResponse.toString());
            out.flush();
            return;
        }

        try {
            switch (method) {
                case "toggleStatus":
                    handleToggleStatus(request, jsonResponse);
                    break;
                case "delete":
                    handleDelete(request, jsonResponse);
                    break;
                case "add":
                    handleAdd(request, jsonResponse);
                    break;
                case "update":
                    handleUpdate(request, jsonResponse);
                    break;
                case "updatePolygon":
                    handleUpdatePolygon(request, jsonResponse);
                    break;
                case "getById":
                    handleGetById(request, jsonResponse);
                    break;
                case "getByCommunity":
                    handleGetByCommunity(request, jsonResponse);
                    break;
                case "checkBuildingNo":
                    handleCheckBuildingNo(request, jsonResponse);
                    break;
                case "getStats":
                    handleGetStats(request, jsonResponse);
                    break;
                default:
                    jsonResponse.append("{\"success\":false,\"message\":\"无效的操作方法\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            jsonResponse.append("{\"success\":false,\"message\":\"系统错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }

        out.print(jsonResponse.toString());
        out.flush();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        doPost(request, response);
    }

    private void handleToggleStatus(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            int status = Integer.parseInt(request.getParameter("status"));
            boolean success = buildingDAO.toggleStatus(id, status);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "状态更新成功" : "状态更新失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleDelete(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            boolean success = buildingDAO.deleteBuilding(id);

            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "删除成功" : "删除失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleAdd(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            Building building = new Building();
            building.setCommunityId(Integer.parseInt(request.getParameter("communityId")));
            building.setBuildingNo(request.getParameter("buildingNo"));
            building.setBuildingName(request.getParameter("buildingName"));
            building.setTotalFloors(Integer.parseInt(request.getParameter("totalFloors")));
            building.setTotalUnits(Integer.parseInt(request.getParameter("totalUnits")));
            building.setTotalRooms(Integer.parseInt(request.getParameter("totalRooms")));
            building.setCoordX(Integer.parseInt(request.getParameter("coordX")));
            building.setCoordY(Integer.parseInt(request.getParameter("coordY")));
            building.setColor(request.getParameter("color"));
            building.setBuildingType(request.getParameter("buildingType"));
            building.setAreaSize(request.getParameter("areaSize") != null ?
                    Double.parseDouble(request.getParameter("areaSize")) : 0.0);
            building.setPolygonCoords(request.getParameter("polygonCoords"));
            building.setStatus(1);

            // 检查楼栋编号是否已存在
            if (buildingDAO.isBuildingNoExists(building.getCommunityId(), building.getBuildingNo(), 0)) {
                jsonResponse.append("{\"success\":false,\"message\":\"楼栋编号已存在，请使用其他编号\"}");
                return;
            }

            boolean success = buildingDAO.addBuilding(building);
            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "添加成功" : "添加失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleUpdate(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Building building = buildingDAO.getBuildingById(id);

            if (building == null) {
                jsonResponse.append("{\"success\":false,\"message\":\"楼栋不存在\"}");
                return;
            }

            building.setBuildingNo(request.getParameter("buildingNo"));
            building.setBuildingName(request.getParameter("buildingName"));
            building.setTotalFloors(Integer.parseInt(request.getParameter("totalFloors")));
            building.setTotalUnits(Integer.parseInt(request.getParameter("totalUnits")));
            building.setTotalRooms(Integer.parseInt(request.getParameter("totalRooms")));
            building.setStatus(Integer.parseInt(request.getParameter("status")));
            building.setCoordX(Integer.parseInt(request.getParameter("coordX")));
            building.setCoordY(Integer.parseInt(request.getParameter("coordY")));
            building.setColor(request.getParameter("color"));
            building.setBuildingType(request.getParameter("buildingType"));
            building.setAreaSize(request.getParameter("areaSize") != null ?
                    Double.parseDouble(request.getParameter("areaSize")) : 0.0);
            building.setPolygonCoords(request.getParameter("polygonCoords"));

            // 检查楼栋编号是否已存在（排除自身）
            if (buildingDAO.isBuildingNoExists(building.getCommunityId(), building.getBuildingNo(), id)) {
                jsonResponse.append("{\"success\":false,\"message\":\"楼栋编号已存在，请使用其他编号\"}");
                return;
            }

            boolean success = buildingDAO.updateBuilding(building);
            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "更新成功" : "更新失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleUpdatePolygon(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            String polygonCoords = request.getParameter("polygonCoords");

            boolean success = buildingDAO.updateBuildingPolygon(id, polygonCoords);
            jsonResponse.append("{\"success\":")
                    .append(success)
                    .append(",\"message\":\"")
                    .append(success ? "多边形更新成功" : "多边形更新失败")
                    .append("\"}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleGetById(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int id = Integer.parseInt(request.getParameter("id"));
            Building building = buildingDAO.getBuildingById(id);

            if (building != null) {
                jsonResponse.append("{\"success\":true,\"data\":{")
                        .append("\"id\":").append(building.getId()).append(",")
                        .append("\"communityId\":").append(building.getCommunityId()).append(",")
                        .append("\"buildingNo\":\"").append(escapeJson(building.getBuildingNo())).append("\",")
                        .append("\"buildingName\":\"").append(escapeJson(building.getBuildingName())).append("\",")
                        .append("\"totalFloors\":").append(building.getTotalFloors()).append(",")
                        .append("\"totalUnits\":").append(building.getTotalUnits()).append(",")
                        .append("\"totalRooms\":").append(building.getTotalRooms()).append(",")
                        .append("\"status\":").append(building.getStatus()).append(",")
                        .append("\"coordX\":").append(building.getCoordX()).append(",")
                        .append("\"coordY\":").append(building.getCoordY()).append(",")
                        .append("\"color\":\"").append(escapeJson(building.getColor())).append("\",")
                        .append("\"polygonCoords\":\"").append(escapeJson(building.getPolygonCoords())).append("\",")
                        .append("\"buildingType\":\"").append(escapeJson(building.getBuildingType())).append("\",")
                        .append("\"areaSize\":").append(building.getAreaSize()).append(",")
                        .append("\"displayName\":\"").append(escapeJson(building.getDisplayName())).append("\",")
                        .append("\"typeName\":\"").append(escapeJson(building.getTypeName())).append("\",")
                        .append("\"statusText\":\"").append(escapeJson(building.getStatusText())).append("\",")
                        .append("\"createTime\":\"").append(building.getCreateTime()).append("\",")
                        .append("\"communityName\":\"").append(escapeJson(building.getCommunityName())).append("\"")
                        .append("}}");
            } else {
                jsonResponse.append("{\"success\":false,\"message\":\"楼栋不存在\"}");
            }
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleGetByCommunity(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int communityId = Integer.parseInt(request.getParameter("communityId"));
            List<Building> buildings = buildingDAO.getBuildingsByCommunityId(communityId);

            jsonResponse.append("{\"success\":true,\"data\":[");
            boolean first = true;
            for (Building building : buildings) {
                if (!first) jsonResponse.append(",");
                first = false;

                jsonResponse.append("{")
                        .append("\"id\":").append(building.getId()).append(",")
                        .append("\"buildingNo\":\"").append(escapeJson(building.getBuildingNo())).append("\",")
                        .append("\"buildingName\":\"").append(escapeJson(building.getBuildingName())).append("\",")
                        .append("\"totalFloors\":").append(building.getTotalFloors()).append(",")
                        .append("\"totalUnits\":").append(building.getTotalUnits()).append(",")
                        .append("\"totalRooms\":").append(building.getTotalRooms()).append(",")
                        .append("\"status\":").append(building.getStatus()).append(",")
                        .append("\"coordX\":").append(building.getCoordX()).append(",")
                        .append("\"coordY\":").append(building.getCoordY()).append(",")
                        .append("\"color\":\"").append(escapeJson(building.getColor())).append("\",")
                        .append("\"polygonCoords\":\"").append(escapeJson(building.getPolygonCoords())).append("\",")
                        .append("\"buildingType\":\"").append(escapeJson(building.getBuildingType())).append("\",")
                        .append("\"areaSize\":").append(building.getAreaSize()).append(",")
                        .append("\"displayName\":\"").append(escapeJson(building.getDisplayName())).append("\",")
                        .append("\"typeName\":\"").append(escapeJson(building.getTypeName())).append("\",")
                        .append("\"statusText\":\"").append(escapeJson(building.getStatusText())).append("\",")
                        .append("\"createTime\":\"").append(building.getCreateTime()).append("\"")
                        .append("}");
            }
            jsonResponse.append("]}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleCheckBuildingNo(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int communityId = Integer.parseInt(request.getParameter("communityId"));
            String buildingNo = request.getParameter("buildingNo");
            int excludeId = request.getParameter("excludeId") != null ?
                    Integer.parseInt(request.getParameter("excludeId")) : 0;

            boolean exists = buildingDAO.isBuildingNoExists(communityId, buildingNo, excludeId);
            jsonResponse.append("{\"exists\":").append(exists).append("}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private void handleGetStats(HttpServletRequest request, StringBuilder jsonResponse) {
        try {
            int communityId = Integer.parseInt(request.getParameter("communityId"));

            int totalBuildings = buildingDAO.getBuildingCount(communityId);
            int totalRooms = buildingDAO.getTotalRooms(communityId);
            int totalFloors = buildingDAO.getTotalFloors(communityId);
            int totalUnits = buildingDAO.getTotalUnits(communityId);

            int residentialCount = buildingDAO.getBuildingCountByType(communityId, "residential");
            int commercialCount = buildingDAO.getBuildingCountByType(communityId, "commercial");
            int officeCount = buildingDAO.getBuildingCountByType(communityId, "office");
            int otherCount = buildingDAO.getBuildingCountByType(communityId, "other");

            jsonResponse.append("{\"success\":true,\"data\":{")
                    .append("\"totalBuildings\":").append(totalBuildings).append(",")
                    .append("\"totalRooms\":").append(totalRooms).append(",")
                    .append("\"totalFloors\":").append(totalFloors).append(",")
                    .append("\"totalUnits\":").append(totalUnits).append(",")
                    .append("\"residentialCount\":").append(residentialCount).append(",")
                    .append("\"commercialCount\":").append(commercialCount).append(",")
                    .append("\"officeCount\":").append(officeCount).append(",")
                    .append("\"otherCount\":").append(otherCount)
                    .append("}}");
        } catch (Exception e) {
            jsonResponse.append("{\"success\":false,\"message\":\"参数错误: ")
                    .append(escapeJson(e.getMessage()))
                    .append("\"}");
        }
    }

    private String escapeJson(String input) {
        if (input == null) return "";
        return input.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t")
                .replace("/", "\\/");
    }
}