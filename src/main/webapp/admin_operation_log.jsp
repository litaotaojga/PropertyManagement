<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <h5 class="mb-0">操作日志</h5>
                    <div>
                        <button id="exportBtn" class="btn btn-success btn-sm me-2">
                            <i class="bx bx-export"></i> 导出
                        </button>
                        <button id="refreshBtn" class="btn btn-primary btn-sm">
                            <i class="bx bx-refresh"></i> 刷新
                        </button>
                    </div>
                </div>
                <hr>

                <!-- 筛选条件 -->
                <div class="row mb-3">
                    <div class="col-md-3 mb-2">
                        <input type="text" id="searchUsername" class="form-control" placeholder="操作人账号">
                    </div>
                    <div class="col-md-2 mb-2">
                        <select id="searchType" class="form-select">
                            <option value="">所有类型</option>
                            <option value="登录">登录</option>
                            <option value="修改参数">修改参数</option>
                            <option value="清理数据">清理数据</option>
                            <option value="导出日志">导出日志</option>
                            <option value="权限设置">权限设置</option>
                            <option value="其他">其他</option>
                        </select>
                    </div>
                    <div class="col-md-2 mb-2">
                        <input type="date" id="startDate" class="form-control" placeholder="开始日期">
                    </div>
                    <div class="col-md-2 mb-2">
                        <input type="date" id="endDate" class="form-control" placeholder="结束日期">
                    </div>
                    <div class="col-md-3 mb-2">
                        <button id="searchBtn" class="btn btn-primary">查询</button>
                        <button id="resetBtn" class="btn btn-secondary ms-2">重置</button>
                    </div>
                </div>

                <!-- 表格 -->
                <div class="table-responsive">
                    <table class="table table-bordered table-hover align-middle">
                        <thead class="table-light">
                        <tr>
                            <th>ID</th>
                            <th>操作人</th>
                            <th>操作类型</th>
                            <th>操作描述</th>
                            <th>IP地址</th>
                            <th>操作时间</th>
                        </tr>
                        </thead>
                        <tbody id="logTableBody">
                        <tr><td colspan="6" class="text-center">加载中...</td></tr>
                        </tbody>
                    </table>
                </div>

                <!-- 分页 -->
                <div class="d-flex justify-content-between align-items-center mt-3">
                    <div>
                        <span>每页显示</span>
                        <select id="pageSize" class="form-select form-select-sm d-inline-block w-auto">
                            <option value="10">10</option>
                            <option value="20" selected>20</option>
                            <option value="50">50</option>
                            <option value="100">100</option>
                        </select>
                        <span>条</span>
                    </div>
                    <nav>
                        <ul class="pagination mb-0" id="pagination"></ul>
                    </nav>
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    let currentPage = 1;
    let pageSize = 20;
    let totalPages = 0;

    function loadLogs() {
        let username = $('#searchUsername').val();
        let operationType = $('#searchType').val();
        let startDate = $('#startDate').val();
        let endDate = $('#endDate').val();

        $.ajax({
            url: '${pageContext.request.contextPath}/admin/operation_log',
            type: 'GET',
            data: {
                page: currentPage,
                limit: pageSize,
                username: username,
                operationType: operationType,
                startDate: startDate,
                endDate: endDate
            },
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    $('#logTableBody').html('<tr><td colspan="6" class="text-center text-danger">' + data.error + '</td></tr>');
                    return;
                }
                let rows = data.rows;
                let total = data.total;
                totalPages = Math.ceil(total / pageSize);
                renderTable(rows);
                renderPagination();
            },
            error: function() {
                $('#logTableBody').html('<tr><td colspan="6" class="text-center text-danger">请求失败，请稍后重试</td></tr>');
            }
        });
    }

    function renderTable(rows) {
        let tbody = $('#logTableBody');
        tbody.empty();
        if (!rows || rows.length === 0) {
            tbody.html('<tr><td colspan="6" class="text-center">暂无数据</td></tr>');
            return;
        }
        for (let i = 0; i < rows.length; i++) {
            let row = rows[i];
            let tr = '<tr>' +
                '<td>' + row.id + '</td>' +
                '<td>' + escapeHtml(row.username) + '</td>' +
                '<td><span class="badge bg-secondary">' + escapeHtml(row.operation_type) + '</span></td>' +
                '<td>' + escapeHtml(row.operation_desc) + '</td>' +
                '<td>' + escapeHtml(row.ip_address) + '</td>' +
                '<td>' + row.create_time + '</td>' +
                '</tr>';
            tbody.append(tr);
        }
    }

    function renderPagination() {
        let pagination = $('#pagination');
        pagination.empty();
        if (totalPages <= 1) return;

        // 上一页
        let prevDisabled = currentPage === 1 ? 'disabled' : '';
        pagination.append('<li class="page-item ' + prevDisabled + '"><a class="page-link" href="#" data-page="' + (currentPage - 1) + '">«</a></li>');

        // 页码
        let start = Math.max(1, currentPage - 2);
        let end = Math.min(totalPages, currentPage + 2);
        for (let i = start; i <= end; i++) {
            let active = i === currentPage ? 'active' : '';
            pagination.append('<li class="page-item ' + active + '"><a class="page-link" href="#" data-page="' + i + '">' + i + '</a></li>');
        }

        // 下一页
        let nextDisabled = currentPage === totalPages ? 'disabled' : '';
        pagination.append('<li class="page-item ' + nextDisabled + '"><a class="page-link" href="#" data-page="' + (currentPage + 1) + '">»</a></li>');

        // 绑定点击事件
        pagination.find('a.page-link').click(function(e) {
            e.preventDefault();
            let page = parseInt($(this).data('page'));
            if (!isNaN(page) && page >= 1 && page <= totalPages) {
                currentPage = page;
                loadLogs();
            }
        });
    }

    function escapeHtml(str) {
        if (!str) return '';
        return str.replace(/[&<>]/g, function(m) {
            if (m === '&') return '&amp;';
            if (m === '<') return '&lt;';
            if (m === '>') return '&gt;';
            return m;
        });
    }

    $(document).ready(function() {
        loadLogs();

        $('#refreshBtn').click(function() {
            loadLogs();
        });

        $('#searchBtn').click(function() {
            currentPage = 1;
            loadLogs();
        });

        $('#resetBtn').click(function() {
            $('#searchUsername').val('');
            $('#searchType').val('');
            $('#startDate').val('');
            $('#endDate').val('');
            currentPage = 1;
            loadLogs();
        });

        $('#pageSize').change(function() {
            pageSize = parseInt($(this).val());
            currentPage = 1;
            loadLogs();
        });

        $('#exportBtn').click(function() {
            let username = $('#searchUsername').val();
            let operationType = $('#searchType').val();
            let startDate = $('#startDate').val();
            let endDate = $('#endDate').val();
            let url = '${pageContext.request.contextPath}/admin/operation_log?action=export' +
                '&username=' + encodeURIComponent(username) +
                '&operationType=' + encodeURIComponent(operationType) +
                '&startDate=' + encodeURIComponent(startDate) +
                '&endDate=' + encodeURIComponent(endDate);
            window.open(url, '_blank');
        });
    });
</script>

<%@ include file="public_admin_footer.jsp" %>