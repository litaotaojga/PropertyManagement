package com.gzsz.servlet;

import com.sun.management.OperatingSystemMXBean;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.lang.management.*;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin/system_monitor_data")
public class SystemMonitorServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        try {
            MonitorData data = collectMonitorData();
            out.write(data.toJson());
        } catch (Exception e) {
            e.printStackTrace(); // 打印到控制台
            out.write("{\"error\":\"" + escapeJson(e.getMessage()) + "\"}");
        } finally {
            out.close();
        }
    }

    private MonitorData collectMonitorData() {
        MonitorData data = new MonitorData();

        // ----- 系统信息（任何异常都不影响整体）-----
        try {
            Runtime runtime = Runtime.getRuntime();
            data.osName = System.getProperty("os.name");
            data.osArch = System.getProperty("os.arch");
            data.osVersion = System.getProperty("os.version");
            data.javaVersion = System.getProperty("java.version");
            data.javaVendor = System.getProperty("java.vendor");
            data.jvmName = System.getProperty("java.vm.name");
            data.serverName = java.net.InetAddress.getLocalHost().getHostName();
            data.serverIp = java.net.InetAddress.getLocalHost().getHostAddress();

            RuntimeMXBean runtimeBean = ManagementFactory.getRuntimeMXBean();
            data.startTime = runtimeBean.getStartTime();
            data.uptime = runtimeBean.getUptime();

            OperatingSystemMXBean osBean = (OperatingSystemMXBean) ManagementFactory.getOperatingSystemMXBean();
            data.availableProcessors = runtime.availableProcessors();
            data.cpuLoad = osBean.getSystemCpuLoad() * 100;
            if (data.cpuLoad < 0) data.cpuLoad = 0;
            data.systemLoadAvg = osBean.getSystemLoadAverage();
            data.totalPhysicalMemory = osBean.getTotalPhysicalMemorySize();
            data.freePhysicalMemory = osBean.getFreePhysicalMemorySize();

            data.maxMemory = runtime.maxMemory();
            data.totalMemory = runtime.totalMemory();
            data.freeMemory = runtime.freeMemory();

            // 内存池
            List<MemoryPoolInfo> pools = new ArrayList<>();
            for (MemoryPoolMXBean pool : ManagementFactory.getMemoryPoolMXBeans()) {
                MemoryUsage usage = pool.getUsage();
                if (usage != null) {
                    MemoryPoolInfo info = new MemoryPoolInfo();
                    info.name = pool.getName();
                    info.used = usage.getUsed();
                    info.committed = usage.getCommitted();
                    info.max = usage.getMax();
                    pools.add(info);
                }
            }
            data.memoryPools = pools;

            // 线程 & 类加载
            ThreadMXBean threadBean = ManagementFactory.getThreadMXBean();
            data.threadCount = threadBean.getThreadCount();
            data.peakThreadCount = threadBean.getPeakThreadCount();

            ClassLoadingMXBean classBean = ManagementFactory.getClassLoadingMXBean();
            data.loadedClassCount = classBean.getLoadedClassCount();
            data.totalLoadedClassCount = classBean.getTotalLoadedClassCount();
            data.unloadedClassCount = classBean.getUnloadedClassCount();

            // GC
            long gcCount = 0, gcTime = 0;
            for (GarbageCollectorMXBean gcBean : ManagementFactory.getGarbageCollectorMXBeans()) {
                gcCount += gcBean.getCollectionCount();
                gcTime += gcBean.getCollectionTime();
            }
            data.gcCount = gcCount;
            data.gcTime = gcTime;

            // 磁盘
            List<DiskInfo> disks = new ArrayList<>();
            for (File root : File.listRoots()) {
                DiskInfo disk = new DiskInfo();
                disk.path = root.getAbsolutePath();
                disk.total = root.getTotalSpace();
                disk.free = root.getFreeSpace();
                disks.add(disk);
            }
            data.disks = disks;
        } catch (Exception e) {
            e.printStackTrace(); // 记录错误，但继续执行
        }

        // ----- 数据库信息（独立捕获，不影响其他数据）-----
        try {
            Connection conn = null;
            Statement stmt = null;
            ResultSet rs = null;
            try {
                Context initCtx = new InitialContext();
                Context envCtx = (Context) initCtx.lookup("java:comp/env");
                // 根据您的实际 JNDI 名称修改，例如 "jdbc/property"
                DataSource ds = (DataSource) envCtx.lookup("jdbc/rationality");
                conn = ds.getConnection();

                if (conn != null) {
                    data.dbConnected = true;
                    DatabaseMetaData meta = conn.getMetaData();
                    data.dbProduct = meta.getDatabaseProductName();
                    data.dbVersion = meta.getDatabaseProductVersion();

                    stmt = conn.createStatement();
                    rs = stmt.executeQuery("SELECT NOW()");
                    if (rs.next()) data.dbTime = rs.getString(1);
                    rs.close();

                    // 获取连接数（可能无权限，忽略异常）
                    try {
                        rs = stmt.executeQuery("SHOW VARIABLES LIKE 'max_connections'");
                        if (rs.next()) data.dbMaxConnections = rs.getInt("Value");
                        rs.close();
                        rs = stmt.executeQuery("SHOW STATUS LIKE 'Threads_connected'");
                        if (rs.next()) data.dbActiveConnections = rs.getInt("Value");
                    } catch (SQLException e) {
                        // 忽略，可能无权限
                    }
                }
            } catch (Exception e) {
                data.dbConnected = false;
                data.dbProduct = e.getMessage();
                // 尝试直连（可选）
                try {
                    Class.forName("com.mysql.cj.jdbc.Driver");
                    String url = "jdbc:mysql://localhost:3306/rationality?useSSL=false&serverTimezone=Asia/Shanghai";
                    conn = DriverManager.getConnection(url, "root", "123456");
                    if (conn != null) {
                        data.dbConnected = true;
                        data.dbProduct = conn.getMetaData().getDatabaseProductName();
                        // 省略其他查询...
                    }
                } catch (Exception ex) {
                    data.dbConnected = false;
                    data.dbProduct = ex.getMessage();
                }
            } finally {
                if (rs != null) try { rs.close(); } catch (Exception e) {}
                if (stmt != null) try { stmt.close(); } catch (Exception e) {}
                if (conn != null) try { conn.close(); } catch (Exception e) {}
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        // ----- 在线用户数 -----
        try {
            Object online = getServletContext().getAttribute("onlineCount");
            data.onlineCount = (online instanceof Integer) ? (Integer) online : 0;
        } catch (Exception e) {
            data.onlineCount = 0;
        }

        data.updateTime = System.currentTimeMillis();
        return data;
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }

    // ---------- 内部数据类 ----------
    class MonitorData {
        String osName = "", osArch = "", osVersion = "", javaVersion = "", javaVendor = "", jvmName = "", serverName = "", serverIp = "";
        long startTime = 0, uptime = 0;
        int availableProcessors = 0;
        double cpuLoad = 0, systemLoadAvg = -1;
        long totalPhysicalMemory = 0, freePhysicalMemory = 0;
        long maxMemory = 0, totalMemory = 0, freeMemory = 0;
        List<MemoryPoolInfo> memoryPools = new ArrayList<>();
        int threadCount = 0, peakThreadCount = 0, loadedClassCount = 0;
        long totalLoadedClassCount = 0, unloadedClassCount = 0;
        long gcCount = 0, gcTime = 0;
        List<DiskInfo> disks = new ArrayList<>();
        boolean dbConnected = false;
        String dbProduct = "", dbVersion = "", dbTime = "";
        int dbActiveConnections = 0, dbMaxConnections = 0;
        int onlineCount = 0;
        long updateTime = 0;

        String toJson() {
            StringBuilder sb = new StringBuilder();
            sb.append("{");
            sb.append("\"osName\":\"").append(escapeJson(osName)).append("\",");
            sb.append("\"osArch\":\"").append(escapeJson(osArch)).append("\",");
            sb.append("\"osVersion\":\"").append(escapeJson(osVersion)).append("\",");
            sb.append("\"javaVersion\":\"").append(escapeJson(javaVersion)).append("\",");
            sb.append("\"javaVendor\":\"").append(escapeJson(javaVendor)).append("\",");
            sb.append("\"jvmName\":\"").append(escapeJson(jvmName)).append("\",");
            sb.append("\"serverName\":\"").append(escapeJson(serverName)).append("\",");
            sb.append("\"serverIp\":\"").append(escapeJson(serverIp)).append("\",");
            sb.append("\"startTime\":").append(startTime).append(",");
            sb.append("\"uptime\":").append(uptime).append(",");
            sb.append("\"availableProcessors\":").append(availableProcessors).append(",");
            sb.append("\"cpuLoad\":").append(cpuLoad).append(",");
            sb.append("\"systemLoadAvg\":").append(systemLoadAvg).append(",");
            sb.append("\"totalPhysicalMemory\":").append(totalPhysicalMemory).append(",");
            sb.append("\"freePhysicalMemory\":").append(freePhysicalMemory).append(",");
            sb.append("\"maxMemory\":").append(maxMemory).append(",");
            sb.append("\"totalMemory\":").append(totalMemory).append(",");
            sb.append("\"freeMemory\":").append(freeMemory).append(",");
            sb.append("\"threadCount\":").append(threadCount).append(",");
            sb.append("\"peakThreadCount\":").append(peakThreadCount).append(",");
            sb.append("\"loadedClassCount\":").append(loadedClassCount).append(",");
            sb.append("\"totalLoadedClassCount\":").append(totalLoadedClassCount).append(",");
            sb.append("\"unloadedClassCount\":").append(unloadedClassCount).append(",");
            sb.append("\"gcCount\":").append(gcCount).append(",");
            sb.append("\"gcTime\":").append(gcTime).append(",");
            sb.append("\"dbConnected\":").append(dbConnected).append(",");
            sb.append("\"dbProduct\":\"").append(escapeJson(dbProduct)).append("\",");
            sb.append("\"dbVersion\":\"").append(escapeJson(dbVersion)).append("\",");
            sb.append("\"dbTime\":\"").append(escapeJson(dbTime)).append("\",");
            sb.append("\"dbActiveConnections\":").append(dbActiveConnections).append(",");
            sb.append("\"dbMaxConnections\":").append(dbMaxConnections).append(",");
            sb.append("\"onlineCount\":").append(onlineCount).append(",");
            sb.append("\"updateTime\":").append(updateTime).append(",");
            sb.append("\"memoryPools\":[");
            if (memoryPools != null) {
                for (int i = 0; i < memoryPools.size(); i++) {
                    if (i > 0) sb.append(",");
                    sb.append(memoryPools.get(i).toJson());
                }
            }
            sb.append("],");
            sb.append("\"disks\":[");
            if (disks != null) {
                for (int i = 0; i < disks.size(); i++) {
                    if (i > 0) sb.append(",");
                    sb.append(disks.get(i).toJson());
                }
            }
            sb.append("]");
            sb.append("}");
            return sb.toString();
        }
    }

    class MemoryPoolInfo {
        String name = "";
        long used = 0, committed = 0, max = -1;
        String toJson() {
            return "{\"name\":\"" + escapeJson(name) + "\",\"used\":" + used + ",\"committed\":" + committed + ",\"max\":" + max + "}";
        }
    }

    class DiskInfo {
        String path = "";
        long total = 0, free = 0;
        String toJson() {
            return "{\"path\":\"" + escapeJson(path) + "\",\"total\":" + total + ",\"free\":" + free + "}";
        }
    }
}