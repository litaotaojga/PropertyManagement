<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <h5 class="mb-0">数据清理工具</h5>
                <p class="text-muted mb-3">系统管理员可清理过期或冗余数据，释放数据库空间</p>
                <hr>

                <!-- 数据统计卡片 -->
                <div class="row" id="statsContainer">
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card shadow-sm h-100 border-start border-primary border-3">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted">操作日志（3个月前）</h6>
                                        <h3 id="oldLogsCount" class="mb-0">--</h3>
                                    </div>
                                    <i class="bx bx-history fs-1 text-primary opacity-50"></i>
                                </div>
                                <button class="btn btn-danger btn-sm mt-3 clean-btn" data-type="oldLogs">清理</button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card shadow-sm h-100 border-start border-warning border-3">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted">过期公告</h6>
                                        <h3 id="expiredNoticesCount" class="mb-0">--</h3>
                                    </div>
                                    <i class="bx bx-bullhorn fs-1 text-warning opacity-50"></i>
                                </div>
                                <button class="btn btn-danger btn-sm mt-3 clean-btn" data-type="expiredNotices">清理</button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card shadow-sm h-100 border-start border-success border-3">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted">历史缴费记录（1年前）</h6>
                                        <h3 id="oldPaymentsCount" class="mb-0">--</h3>
                                    </div>
                                    <i class="bx bx-credit-card fs-1 text-success opacity-50"></i>
                                </div>
                                <button class="btn btn-danger btn-sm mt-3 clean-btn" data-type="oldPayments">清理</button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card shadow-sm h-100 border-start border-info border-3">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted">历史报修记录（1年前）</h6>
                                        <h3 id="oldRepairsCount" class="mb-0">--</h3>
                                    </div>
                                    <i class="bx bx-wrench fs-1 text-info opacity-50"></i>
                                </div>
                                <button class="btn btn-danger btn-sm mt-3 clean-btn" data-type="oldRepairs">清理</button>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-6 col-lg-4 mb-3">
                        <div class="card shadow-sm h-100 border-start border-danger border-3">
                            <div class="card-body">
                                <div class="d-flex justify-content-between align-items-center">
                                    <div>
                                        <h6 class="text-muted">历史投诉建议（1年前）</h6>
                                        <h3 id="oldComplaintsCount" class="mb-0">--</h3>
                                    </div>
                                    <i class="bx bx-message-dots fs-1 text-danger opacity-50"></i>
                                </div>
                                <button class="btn btn-danger btn-sm mt-3 clean-btn" data-type="oldComplaints">清理</button>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="alert alert-warning mt-3" role="alert">
                    <i class="bx bx-info-circle"></i> 注意：清理操作将永久删除数据，建议在清理前备份数据库。
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    // 加载统计数据
    function loadStats() {
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/data_clean',
            type: 'GET',
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    alert('加载统计数据失败：' + data.error);
                    return;
                }
                $('#oldLogsCount').text(data.oldLogs || 0);
                $('#expiredNoticesCount').text(data.expiredNotices || 0);
                $('#oldPaymentsCount').text(data.oldPayments || 0);
                $('#oldRepairsCount').text(data.oldRepairs || 0);
                $('#oldComplaintsCount').text(data.oldComplaints || 0);
            },
            error: function() {
                alert('请求统计数据失败，请检查网络');
            }
        });
    }

    // 执行清理
    function cleanData(type, countElementId) {
        let count = parseInt($(countElementId).text());
        if (count === 0) {
            alert('没有需要清理的数据');
            return;
        }

        if (!confirm('确定要清理 ' + count + ' 条记录吗？此操作不可恢复！')) {
            return;
        }

        $.ajax({
            url: '${pageContext.request.contextPath}/admin/data_clean',
            type: 'POST',
            data: { type: type },
            dataType: 'json',
            success: function(res) {
                if (res.success) {
                    alert('清理成功，共删除 ' + res.affectedRows + ' 条记录');
                    loadStats(); // 刷新统计数据
                } else {
                    alert('清理失败：' + (res.message || '未知错误'));
                }
            },
            error: function() {
                alert('请求失败，请重试');
            }
        });
    }

    $(document).ready(function() {
        loadStats();

        $('.clean-btn').click(function() {
            let type = $(this).data('type');
            let countId = '#' + type + 'Count';
            cleanData(type, countId);
        });
    });
</script>

<style>
    .card .btn-danger {
        width: 80px;
    }
    .card .bx {
        transition: transform 0.2s;
    }
    .card:hover .bx {
        transform: scale(1.05);
    }
</style>

<%@ include file="public_admin_footer.jsp" %>