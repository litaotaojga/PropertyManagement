<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between">
                    <div>
                        <h5 class="mb-0">系统监控仪表板</h5>
                        <p class="text-muted mb-0">实时服务器状态、资源使用率与数据库健康检查</p>
                    </div>
                    <div>
                        <button id="refreshBtn" class="btn btn-primary btn-sm px-3">
                            <i class="bx bx-refresh"></i> 刷新
                        </button>
                        <label class="switch switch-sm ms-2">
                            <input type="checkbox" id="autoRefreshToggle" checked>
                            <span class="slider round"></span>
                            <span class="ms-2 small">自动刷新(5s)</span>
                        </label>
                    </div>
                </div>
                <hr>

                <div id="monitorContent">
                    <div class="text-center py-5">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">加载中...</span>
                        </div>
                        <p class="mt-2">正在获取监控数据...</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    //<![CDATA[
    // 格式化字节大小
    function formatBytes(bytes) {
        if (bytes === 0) return '0 B';
        const k = 1024;
        const sizes = ['B', 'KB', 'MB', 'GB', 'TB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    // 格式化时长（毫秒 -> 天时分秒）
    function formatDuration(ms) {
        if (ms < 0) return '0秒';
        let seconds = Math.floor(ms / 1000);
        let days = Math.floor(seconds / 86400);
        let hours = Math.floor((seconds % 86400) / 3600);
        let minutes = Math.floor((seconds % 3600) / 60);
        let secs = seconds % 60;
        let parts = [];
        if (days > 0) parts.push(days + '天');
        if (hours > 0) parts.push(hours + '小时');
        if (minutes > 0) parts.push(minutes + '分');
        if (secs > 0 || parts.length === 0) parts.push(secs + '秒');
        return parts.join('');
    }

    // 更新页面（使用字符串拼接，避免 JSP 解析 EL）
    function updateMonitor(data) {
        if (!data) return;
        var html = '';

        // 第一行：系统信息 + CPU/内存 + JVM概览
        html += '<div class="row mt-3">' +
            '<div class="col-md-6 col-lg-4 mb-3">' +
            '<div class="card shadow-sm h-100 stat-card">' +
            '<div class="card-body">' +
            '<div class="d-flex align-items-center">' +
            '<div class="quick-action-icon bg-light-primary text-primary me-3">' +
            '<i class="bx bx-server fs-3"></i>' +
            '</div>' +
            '<div>' +
            '<h6 class="mb-0">服务器信息</h6>' +
            '<p class="small text-muted mb-0">主机名: ' + data.serverName + '<br>IP地址: ' + data.serverIp + '</p>' +
            '</div>' +
            '</div>' +
            '<div class="mt-3">' +
            '<table class="table table-sm table-borderless small">' +
            '<tr><td width="40%">操作系统:</td><td><strong>' + data.osName + ' ' + data.osArch + '</strong></td></tr>' +
            '<tr><td>系统版本:</td><td>' + data.osVersion + '</td></tr>' +
            '<tr><td>Java版本:</td><td>' + data.javaVersion + ' (' + data.javaVendor + ')</td></tr>' +
            '<tr><td>JVM名称:</td><td>' + data.jvmName + '</td></tr>' +
            '<tr><td>启动时间:</td><td>' + new Date(data.startTime).toLocaleString() + '</td></tr>' +
            '<tr><td>运行时长:</td><td class="text-success fw-bold">' + formatDuration(data.uptime) + '</td></tr>' +
            '</table>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-6 col-lg-4 mb-3">' +
            '<div class="card shadow-sm h-100 stat-card">' +
            '<div class="card-body">' +
            '<h6><i class="bx bx-chip"></i> CPU & 物理内存</h6>' +
            '<div class="mt-3">' +
            '<div class="mb-3">' +
            '<div class="d-flex justify-content-between">' +
            '<span>CPU 使用率</span>' +
            '<span>' + data.cpuLoad.toFixed(1) + '%</span>' +
            '</div>' +
            '<div class="progress" style="height: 10px;">' +
            '<div class="progress-bar bg-danger" style="width: ' + data.cpuLoad + '%"></div>' +
            '</div>' +
            '<small class="text-muted">核心数: ' + data.availableProcessors + ' | 负载: ' + (data.systemLoadAvg >=0 ? data.systemLoadAvg.toFixed(2) : 'N/A') + '</small>' +
            '</div>' +
            '<div class="mb-3">' +
            '<div class="d-flex justify-content-between">' +
            '<span>物理内存</span>' +
            '<span>' + ((data.totalPhysicalMemory - data.freePhysicalMemory) / data.totalPhysicalMemory * 100).toFixed(1) + '% (已用 ' + formatBytes(data.totalPhysicalMemory - data.freePhysicalMemory) + ' / 总计 ' + formatBytes(data.totalPhysicalMemory) + ')</span>' +
            '</div>' +
            '<div class="progress" style="height: 10px;">' +
            '<div class="progress-bar bg-info" style="width: ' + ((data.totalPhysicalMemory - data.freePhysicalMemory) / data.totalPhysicalMemory * 100) + '%"></div>' +
            '</div>' +
            '</div>' +
            '<div>' +
            '<div class="d-flex justify-content-between">' +
            '<span>磁盘 (系统盘)</span>' +
            '<span>' + (data.disks[0] ? ((data.disks[0].total - data.disks[0].free) / data.disks[0].total * 100).toFixed(1) : 0) + '% (已用 ' + (data.disks[0] ? formatBytes(data.disks[0].total - data.disks[0].free) : 0) + ' / 总计 ' + (data.disks[0] ? formatBytes(data.disks[0].total) : 0) + ')</span>' +
            '</div>' +
            '<div class="progress" style="height: 10px;">' +
            '<div class="progress-bar bg-warning" style="width: ' + (data.disks[0] ? (data.disks[0].total - data.disks[0].free) / data.disks[0].total * 100 : 0) + '%"></div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-6 col-lg-4 mb-3">' +
            '<div class="card shadow-sm h-100 stat-card">' +
            '<div class="card-body">' +
            '<h6><i class="bx bx-data"></i> JVM 内存 (堆内存)</h6>' +
            '<div class="mt-3">' +
            '<div class="mb-2">' +
            '<div class="d-flex justify-content-between">' +
            '<span>堆内存使用率</span>' +
            '<span>' + ((data.maxMemory - data.freeMemory) / data.maxMemory * 100).toFixed(1) + '% (' + formatBytes(data.maxMemory - data.freeMemory) + ' / ' + formatBytes(data.maxMemory) + ')</span>' +
            '</div>' +
            '<div class="progress" style="height: 10px;">' +
            '<div class="progress-bar bg-success" style="width: ' + ((data.maxMemory - data.freeMemory) / data.maxMemory * 100) + '%"></div>' +
            '</div>' +
            '</div>' +
            '<div class="mb-2">' +
            '<div class="d-flex justify-content-between">' +
            '<span>非堆内存</span>' +
            '<span>' + formatBytes(data.totalMemory - data.freeMemory - (data.maxMemory - data.freeMemory)) + ' / ' + formatBytes(data.totalMemory) + '</span>' +
            '</div>' +
            '</div>' +
            '<hr class="my-2">' +
            '<div class="row small">' +
            '<div class="col-6">' +
            '<span>线程数:</span> <strong>' + data.threadCount + '</strong> / 峰值 ' + data.peakThreadCount +
            '</div>' +
            '<div class="col-6">' +
            '<span>类加载:</span> <strong>' + data.loadedClassCount + '</strong>' +
            '</div>' +
            '<div class="col-12 mt-1">' +
            '<span>GC次数/耗时:</span> ' + data.gcCount + ' / ' + data.gcTime + ' ms' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>';

        // 第二行：数据库 + 应用信息
        html += '<div class="row mt-2">' +
            '<div class="col-md-6 mb-3">' +
            '<div class="card shadow-sm h-100">' +
            '<div class="card-header bg-transparent">' +
            '<h6 class="mb-0"><i class="bx bx-database"></i> 数据库健康检查</h6>' +
            '</div>' +
            '<div class="card-body">';
        if (data.dbConnected) {
            html += '<div class="alert alert-success py-2 small">' +
                '<i class="bx bx-check-circle"></i> 数据库连接正常' +
                '</div>' +
                '<table class="table table-sm table-borderless small">' +
                '<tr><td width="40%">数据库产品:</td><td><strong>' + data.dbProduct + '</strong></td></tr>' +
                '<tr><td>版本:</td><td>' + data.dbVersion + '</td></tr>' +
                '<tr><td>数据库时间:</td><td>' + data.dbTime + '</td></tr>' +
                '<tr><td>活跃连接数:</td><td><span class="badge bg-info">' + data.dbActiveConnections + '</span> / 最大 ' + data.dbMaxConnections + '</td></tr>' +
                '<tr><td>连接池状态:</td><td class="text-success">Active</td></tr>' +
                '</table>';
        } else {
            html += '<div class="alert alert-danger py-2 small">' +
                '<i class="bx bx-error-circle"></i> 数据库连接失败: ' + data.dbProduct +
                '</div>' +
                '<p class="text-muted small mb-0">请检查数据源配置或网络连接。</p>';
        }
        html += '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-6 mb-3">' +
            '<div class="card shadow-sm h-100">' +
            '<div class="card-header bg-transparent">' +
            '<h6 class="mb-0"><i class="bx bx-group"></i> 应用与会话信息</h6>' +
            '</div>' +
            '<div class="card-body">' +
            '<div class="row text-center">' +
            '<div class="col-6">' +
            '<div class="border rounded p-2">' +
            '<h3 class="mb-0 text-primary">' + data.onlineCount + '</h3>' +
            '<small class="text-muted">当前在线用户</small>' +
            '</div>' +
            '</div>' +
            '<div class="col-6">' +
            '<div class="border rounded p-2">' +
            '<h3 class="mb-0 text-success">' + data.threadCount + '</h3>' +
            '<small class="text-muted">活跃线程数</small>' +
            '</div>' +
            '</div>' +
            '<div class="col-6 mt-3">' +
            '<div class="border rounded p-2">' +
            '<h3 class="mb-0 text-warning">' + data.loadedClassCount + '</h3>' +
            '<small class="text-muted">已加载类数量</small>' +
            '</div>' +
            '</div>' +
            '<div class="col-6 mt-3">' +
            '<div class="border rounded p-2">' +
            '<h3 class="mb-0 text-info">' + formatDuration(data.uptime) + '</h3>' +
            '<small class="text-muted">系统已运行时间</small>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<hr>' +
            '<div class="small text-muted">' +
            '<i class="bx bx-time-five"></i> 最后刷新: ' + new Date(data.updateTime).toLocaleString() +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>';

        // 第三行：磁盘分区详情
        html += '<div class="row mt-2">' +
            '<div class="col-md-12 mb-3">' +
            '<div class="card shadow-sm">' +
            '<div class="card-header bg-transparent">' +
            '<h6 class="mb-0"><i class="bx bx-bar-chart-alt-2"></i> 磁盘分区使用详情</h6>' +
            '</div>' +
            '<div class="card-body">' +
            '<div class="table-responsive">' +
            '<table class="table table-sm table-bordered align-middle">' +
            '<thead class="table-light">' +
            '<tr><th>盘符/路径</th><th>总容量</th><th>已用空间</th><th>可用空间</th><th>使用率</th><th>状态</th></tr>' +
            '</thead>' +
            '<tbody>';
        for (var i = 0; i < data.disks.length; i++) {
            var disk = data.disks[i];
            var used = disk.total - disk.free;
            var percent = disk.total === 0 ? 0 : (used / disk.total * 100);
            var status = percent > 85 ? '危险' : (percent > 70 ? '警告' : '正常');
            var badgeClass = percent > 85 ? 'bg-danger' : (percent > 70 ? 'bg-warning' : 'bg-success');
            html += '<tr>' +
                '<td>' + disk.path + '</td>' +
                '<td>' + formatBytes(disk.total) + '</td>' +
                '<td>' + formatBytes(used) + '</td>' +
                '<td>' + formatBytes(disk.free) + '</td>' +
                '<td>' +
                '<div class="d-flex align-items-center gap-2">' +
                '<div class="progress flex-grow-1" style="height: 6px;">' +
                '<div class="progress-bar ' + badgeClass + '" style="width: ' + percent + '%"></div>' +
                '</div>' +
                '<span>' + percent.toFixed(1) + '%</span>' +
                '</div>' +
                '</td>' +
                '<td><span class="badge ' + badgeClass + '">' + status + '</span></td>' +
                '</tr>';
        }
        html += '</tbody>' +
            '</table>' +
            '</div>' +
            '<div class="alert alert-light border mt-2 small">' +
            '<i class="bx bx-info-circle"></i> 提示：磁盘使用率超过85%建议及时清理或扩容，避免影响系统运行。' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>';

        // 第四行：内存池详情 + 系统建议
        html += '<div class="row mt-2">' +
            '<div class="col-md-6 mb-3">' +
            '<div class="card shadow-sm">' +
            '<div class="card-header bg-transparent">' +
            '<h6 class="mb-0"><i class="bx bx-stats"></i> JVM 内存池详情</h6>' +
            '</div>' +
            '<div class="card-body">' +
            '<table class="table table-sm table-striped">' +
            '<thead><tr><th>内存区域</th><th>已用</th><th>已提交</th><th>最大值</th></tr></thead>' +
            '<tbody>';
        for (var j = 0; j < data.memoryPools.length; j++) {
            var pool = data.memoryPools[j];
            html += '<tr>' +
                '<td>' + pool.name + '</td>' +
                '<td>' + formatBytes(pool.used) + '</td>' +
                '<td>' + formatBytes(pool.committed) + '</td>' +
                '<td>' + (pool.max === -1 ? '无限制' : formatBytes(pool.max)) + '</td>' +
                '</tr>';
        }
        html += '</tbody>' +
            '</table>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '<div class="col-md-6 mb-3">' +
            '<div class="card shadow-sm">' +
            '<div class="card-header bg-transparent">' +
            '<h6 class="mb-0"><i class="bx bx-cog"></i> 系统参数与建议</h6>' +
            '</div>' +
            '<div class="card-body">' +
            '<ul class="list-group list-group-flush small">' +
            '<li class="list-group-item d-flex justify-content-between align-items-center">' +
            'JVM 最大内存(-Xmx)' +
            '<span class="badge bg-secondary">' + formatBytes(data.maxMemory) + '</span>' +
            '</li>' +
            '<li class="list-group-item d-flex justify-content-between align-items-center">' +
            '初始堆内存(-Xms)' +
            '<span class="badge bg-secondary">' + formatBytes(data.totalMemory) + '</span>' +
            '</li>' +
            '<li class="list-group-item d-flex justify-content-between align-items-center">' +
            '操作系统最大文件句柄' +
            '<span class="badge bg-secondary">未检测</span>' +
            '</li>' +
            '<li class="list-group-item d-flex justify-content-between align-items-center">' +
            'Tomcat 线程池(预估)' +
            '<span class="badge bg-info">最大200</span>' +
            '</li>' +
            '</ul>' +
            '<div class="mt-3 text-muted small">' +
            '<i class="bx bx-bulb"></i> 优化建议：';
        var heapPercent = (data.maxMemory - data.freeMemory) / data.maxMemory * 100;
        var diskPercent = data.disks[0] ? ((data.disks[0].total - data.disks[0].free) / data.disks[0].total * 100) : 0;
        if (heapPercent > 85) {
            html += '堆内存使用率较高，考虑增加-Xmx值或检查内存泄漏。';
        } else if (diskPercent > 85) {
            html += '磁盘空间紧张，请清理无用文件。';
        } else {
            html += '当前系统资源充足，运行状态良好。';
        }
        html += '</div>' +
            '</div>' +
            '</div>' +
            '</div>' +
            '</div>';

        document.getElementById('monitorContent').innerHTML = html;
    }

    let timer = null;
    let autoRefresh = true;

    function loadData() {
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/system_monitor_data',
            type: 'GET',
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    $('#monitorContent').html('<div class="alert alert-danger">数据加载失败: ' + data.error + '</div>');
                    return;
                }
                updateMonitor(data);
            },
            error: function(xhr, status, error) {
                $('#monitorContent').html('<div class="alert alert-danger">请求监控数据失败: ' + error + '</div>');
            }
        });
    }

    function startAutoRefresh() {
        if (timer) clearInterval(timer);
        timer = setInterval(function() {
            if (autoRefresh) {
                loadData();
            }
        }, 5000);
    }

    function stopAutoRefresh() {
        if (timer) {
            clearInterval(timer);
            timer = null;
        }
    }

    $(document).ready(function() {
        loadData();
        $('#autoRefreshToggle').change(function() {
            autoRefresh = $(this).is(':checked');
            if (autoRefresh) {
                startAutoRefresh();
            } else {
                stopAutoRefresh();
            }
        });
        $('#refreshBtn').click(function() {
            loadData();
        });
        startAutoRefresh();
    });
    //]]>
</script>

<style>
    .switch {
        position: relative;
        display: inline-block;
        width: 40px;
        height: 20px;
    }
    .switch input {
        opacity: 0;
        width: 0;
        height: 0;
    }
    .slider {
        position: absolute;
        cursor: pointer;
        top: 0;
        left: 0;
        right: 0;
        bottom: 0;
        background-color: #ccc;
        transition: .4s;
        border-radius: 34px;
    }
    .slider:before {
        position: absolute;
        content: "";
        height: 14px;
        width: 14px;
        left: 3px;
        bottom: 3px;
        background-color: white;
        transition: .4s;
        border-radius: 50%;
    }
    input:checked + .slider {
        background-color: #0d6efd;
    }
    input:checked + .slider:before {
        transform: translateX(20px);
    }
    .slider.round {
        border-radius: 34px;
    }
    .slider.round:before {
        border-radius: 50%;
    }
</style>

<%@ include file="public_admin_footer.jsp" %>