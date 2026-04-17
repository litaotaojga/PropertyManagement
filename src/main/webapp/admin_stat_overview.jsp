<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<!-- 引入 ECharts -->
<script src="https://cdn.jsdelivr.net/npm/echarts@5.4.3/dist/echarts.min.js"></script>

<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <h5 class="mb-0">数据概览仪表板</h5>
                    <button id="refreshBtn" class="btn btn-primary btn-sm">
                        <i class="bx bx-refresh"></i> 刷新
                    </button>
                </div>
                <hr>

                <!-- 统计卡片区域 -->
                <div class="row" id="statsCards">
                    <!-- 动态加载 -->
                    <div class="text-center py-5">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">加载中...</span>
                        </div>
                        <p class="mt-2">正在加载统计数据...</p>
                    </div>
                </div>

                <!-- 图表区域 -->
                <div class="row mt-4" id="chartsArea" style="display:none;">
                    <div class="col-md-6 mb-3">
                        <div class="card shadow-sm">
                            <div class="card-header bg-transparent">
                                <h6 class="mb-0"><i class="bx bx-line-chart"></i> 近6个月缴费趋势</h6>
                            </div>
                            <div class="card-body">
                                <div id="feeTrendChart" style="height: 300px;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 mb-3">
                        <div class="card shadow-sm">
                            <div class="card-header bg-transparent">
                                <h6 class="mb-0"><i class="bx bx-pie-chart-alt"></i> 用户角色分布</h6>
                            </div>
                            <div class="card-body">
                                <div id="userRoleChart" style="height: 300px;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 mb-3">
                        <div class="card shadow-sm">
                            <div class="card-header bg-transparent">
                                <h6 class="mb-0"><i class="bx bx-bar-chart-alt-2"></i> 报修状态分布</h6>
                            </div>
                            <div class="card-body">
                                <div id="repairStatusChart" style="height: 300px;"></div>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 mb-3">
                        <div class="card shadow-sm">
                            <div class="card-header bg-transparent">
                                <h6 class="mb-0"><i class="bx bx-pie-chart-alt"></i> 费用类型占比</h6>
                            </div>
                            <div class="card-body">
                                <div id="feeTypeChart" style="height: 300px;"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    let charts = {};

    // 格式化数字（添加千分位）
    function formatNumber(num) {
        return num.toString().replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    }

    // 渲染统计卡片
    function renderCards(data) {
        let html = '';

        // 第一行：用户统计
        html += '<div class="col-md-3 mb-3"><div class="card bg-primary text-white"><div class="card-body"><h5 class="card-title">总用户数</h5><h2 class="mb-0">' + formatNumber(data.userTotal) + '</h2><small>近7天新增 ' + data.userRecent7Days + ' 人</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-success text-white"><div class="card-body"><h5 class="card-title">小区总数</h5><h2 class="mb-0">' + formatNumber(data.communityTotal) + '</h2><small>楼栋: ' + formatNumber(data.buildingTotal) + ' | 房间: ' + formatNumber(data.roomTotal) + '</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-info text-white"><div class="card-body"><h5 class="card-title">已缴费用总额</h5><h2 class="mb-0">¥' + formatNumber(data.totalFeePaid.toFixed(2)) + '</h2><small>历史累计</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-warning text-dark"><div class="card-body"><h5 class="card-title">报修总数</h5><h2 class="mb-0">' + formatNumber(data.repairTotal) + '</h2><small>平均评分: ' + (data.avgRating ? data.avgRating.toFixed(1) : '暂无') + ' 分</small></div></div></div>';

        // 第二行
        html += '<div class="col-md-3 mb-3"><div class="card bg-secondary text-white"><div class="card-body"><h5 class="card-title">投诉建议</h5><h2 class="mb-0">' + formatNumber(data.complaintTotal) + '</h2><small>待处理: ' + (data.complaintStatus.pending || 0) + '</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-dark text-white"><div class="card-body"><h5 class="card-title">有效公告</h5><h2 class="mb-0">' + formatNumber(data.noticeTotal) + '</h2><small>当前生效中</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-danger text-white"><div class="card-body"><h5 class="card-title">设施设备</h5><h2 class="mb-0">' + formatNumber(data.facilityTotal) + '</h2><small>正常运行/维护中</small></div></div></div>';
        html += '<div class="col-md-3 mb-3"><div class="card bg-light text-dark"><div class="card-body"><h5 class="card-title">总面积</h5><h2 class="mb-0">' + formatNumber(data.totalArea) + ' m²</h2><small>管理总建筑面积</small></div></div></div>';

        $('#statsCards').html(html);
    }

    // 渲染所有图表
    function renderCharts(data) {
        // 近6个月缴费趋势折线图
        if (charts.feeTrend) charts.feeTrend.dispose();
        let feeTrendChart = echarts.init(document.getElementById('feeTrendChart'));
        let months = data.feeByMonth.map(item => item.month);
        let amounts = data.feeByMonth.map(item => item.total);
        feeTrendChart.setOption({
            tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
            xAxis: { type: 'category', data: months, name: '月份' },
            yAxis: { type: 'value', name: '金额 (元)' },
            series: [{ name: '缴费金额', type: 'line', data: amounts, smooth: true, areaStyle: {} }]
        });
        charts.feeTrend = feeTrendChart;

        // 用户角色分布饼图
        if (charts.userRole) charts.userRole.dispose();
        let userRoleChart = echarts.init(document.getElementById('userRoleChart'));
        let roleNames = Object.keys(data.userByRole);
        let roleCounts = Object.values(data.userByRole);
        userRoleChart.setOption({
            tooltip: { trigger: 'item' },
            legend: { orient: 'vertical', left: 'left' },
            series: [{ type: 'pie', radius: '50%', data: roleNames.map((name, i) => ({ name, value: roleCounts[i] })), label: { show: true } }]
        });
        charts.userRole = userRoleChart;

        // 报修状态分布饼图
        if (charts.repairStatus) charts.repairStatus.dispose();
        let repairStatusChart = echarts.init(document.getElementById('repairStatusChart'));
        let statusNames = Object.keys(data.repairStatus);
        let statusCounts = Object.values(data.repairStatus);
        repairStatusChart.setOption({
            tooltip: { trigger: 'item' },
            legend: { orient: 'vertical', left: 'left' },
            series: [{ type: 'pie', radius: '50%', data: statusNames.map((name, i) => ({ name, value: statusCounts[i] })), label: { show: true } }]
        });
        charts.repairStatus = repairStatusChart;

        // 费用类型占比饼图
        if (charts.feeType) charts.feeType.dispose();
        let feeTypeChart = echarts.init(document.getElementById('feeTypeChart'));
        let typeNames = data.feeByType.map(item => item.type);
        let typeAmounts = data.feeByType.map(item => item.total);
        feeTypeChart.setOption({
            tooltip: { trigger: 'item' },
            legend: { orient: 'vertical', left: 'left' },
            series: [{ type: 'pie', radius: '50%', data: typeNames.map((name, i) => ({ name, value: typeAmounts[i] })), label: { show: true } }]
        });
        charts.feeType = feeTypeChart;
    }

    // 加载数据
    function loadStats() {
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/stat_overview',
            type: 'GET',
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    $('#statsCards').html('<div class="alert alert-danger">加载失败: ' + data.error + '</div>');
                    return;
                }
                renderCards(data);
                $('#chartsArea').show();
                renderCharts(data);
            },
            error: function(xhr, status, error) {
                $('#statsCards').html('<div class="alert alert-danger">请求失败: ' + error + '</div>');
            }
        });
    }

    $(document).ready(function() {
        loadStats();
        $('#refreshBtn').click(function() {
            loadStats();
        });
        // 窗口大小变化时调整图表尺寸
        $(window).resize(function() {
            for (let key in charts) {
                if (charts[key] && charts[key].resize) charts[key].resize();
            }
        });
    });
</script>

<%@ include file="public_admin_footer.jsp" %>