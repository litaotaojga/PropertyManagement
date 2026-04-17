<%@ page import="org.apache.poi.xssf.usermodel.XSSFWorkbook" %>
<%
    XSSFWorkbook wb = new XSSFWorkbook();
    out.print("POI 正常加载！");
    wb.close();
%>