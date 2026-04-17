<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-10 mx-auto">
        <div class="card">
            <div class="card-body">
                <h5 class="mb-0">报表导出工具</h5>
                <p class="text-muted mb-3">选择报表类型，导出数据为 CSV 格式（可用 Excel 打开）</p>
                <hr>

                <div class="row">
                    <!-- 用户报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm">
                            <div class="card-body text-center">
                                <i class="bx bx-group fs-1 text-primary mb-3"></i>
                                <h5 class="card-title">用户报表</h5>
                                <p class="card-text text-muted">导出所有注册用户信息，包括账号、角色、状态、登录记录等。</p>
                                <button class="btn btn-primary export-btn" data-type="user">导出用户报表</button>
                            </div>
                        </div>
                    </div>

                    <!-- 费用报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm">
                            <div class="card-body text-center">
                                <i class="bx bx-credit-card fs-1 text-success mb-3"></i>
                                <h5 class="card-title">费用报表</h5>
                                <p class="card-text text-muted">导出所有缴费记录，包含费用类型、金额、支付方式、房屋地址等。</p>
                                <button class="btn btn-primary export-btn" data-type="fee">导出费用报表</button>
                            </div>
                        </div>
                    </div>

                    <!-- 公告报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm">
                            <div class="card-body text-center">
                                <i class="bx bx-bullhorn fs-1 text-warning mb-3"></i>
                                <h5 class="card-title">公告报表</h5>
                                <p class="card-text text-muted">导出所有公告，包括标题、内容、发布人、有效期等。</p>
                                <button class="btn btn-primary export-btn" data-type="notice">导出公告报表</button>
                            </div>
                        </div>
                    </div>

                    <!-- 报修报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm">
                            <div class="card-body text-center">
                                <i class="bx bx-wrench fs-1 text-info mb-3"></i>
                                <h5 class="card-title">报修报表</h5>
                                <p class="card-text text-muted">导出所有报修记录，包含报修人、状态、费用、评分等。</p>
                                <button class="btn btn-primary export-btn" data-type="repair">导出报修报表</button>
                            </div>
                        </div>
                    </div>

                    <!-- 投诉建议报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm">
                            <div class="card-body text-center">
                                <i class="bx bx-message-dots fs-1 text-danger mb-3"></i>
                                <h5 class="card-title">投诉建议报表</h5>
                                <p class="card-text text-muted">导出所有投诉建议，包含类型、内容、回复等。</p>
                                <button class="btn btn-primary export-btn" data-type="complaint">导出投诉报表</button>
                            </div>
                        </div>
                    </div>

                    <!-- 预留其他报表 -->
                    <div class="col-md-6 mb-3">
                        <div class="card h-100 border shadow-sm bg-light">
                            <div class="card-body text-center">
                                <i class="bx bx-file fs-1 text-secondary mb-3"></i>
                                <h5 class="card-title">其他报表</h5>
                                <p class="card-text text-muted">后续可扩展更多自定义报表。</p>
                                <button class="btn btn-secondary" disabled>敬请期待</button>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="alert alert-info mt-4" role="alert">
                    <i class="bx bx-info-circle"></i> 提示：导出的文件为 CSV 格式，使用 Excel 打开时请选择“数据 → 自文本/CSV”并设置编码为 UTF-8，以避免中文乱码。
                </div>
            </div>
        </div>
    </div>
</div>

<script>
    $(document).ready(function() {
        $('.export-btn').click(function() {
            var type = $(this).data('type');
            // 构造下载链接，触发下载
            window.location.href = '${pageContext.request.contextPath}/admin/report_export?type=' + type;
        });
    });
</script>

<%@ include file="public_admin_footer.jsp" %>