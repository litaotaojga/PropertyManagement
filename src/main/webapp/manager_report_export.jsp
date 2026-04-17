<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_manager_header_new.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <h5 class="mb-0">报表导出工具</h5>
                <p class="text-muted mb-3">选择要导出的报表类型，系统将生成 CSV 文件并下载（可用 Excel 打开）</p>
                <hr>

                <div class="row">
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-primary">
                            <div class="card-body text-center">
                                <i class="bx bx-building fs-1 text-primary"></i>
                                <h5 class="mt-2">楼栋报表</h5>
                                <p class="small text-muted">导出所管辖小区的楼栋信息</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=building" class="btn btn-primary btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-success">
                            <div class="card-body text-center">
                                <i class="bx bx-home fs-1 text-success"></i>
                                <h5 class="mt-2">房间报表</h5>
                                <p class="small text-muted">导出所管辖小区的房间信息</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=room" class="btn btn-success btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-warning">
                            <div class="card-body text-center">
                                <i class="bx bx-car fs-1 text-warning"></i>
                                <h5 class="mt-2">车位报表</h5>
                                <p class="small text-muted">导出所有车位信息</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=parking" class="btn btn-warning btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-info">
                            <div class="card-body text-center">
                                <i class="bx bx-water fs-1 text-info"></i>
                                <h5 class="mt-2">水费报表</h5>
                                <p class="small text-muted">导出所管辖小区的水费账单</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=water_bill" class="btn btn-info btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-danger">
                            <div class="card-body text-center">
                                <i class="bx bx-flash fs-1 text-danger"></i>
                                <h5 class="mt-2">电费报表</h5>
                                <p class="small text-muted">导出所管辖小区的电费账单</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=electricity_bill" class="btn btn-danger btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-secondary">
                            <div class="card-body text-center">
                                <i class="bx bx-wrench fs-1 text-secondary"></i>
                                <h5 class="mt-2">维修费报表</h5>
                                <p class="small text-muted">导出所管辖小区的维修费账单</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=maintenance_bill" class="btn btn-secondary btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-dark">
                            <div class="card-body text-center">
                                <i class="bx bx-message-dots fs-1 text-dark"></i>
                                <h5 class="mt-2">投诉建议报表</h5>
                                <p class="small text-muted">导出所管辖小区的投诉建议记录</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=complaint" class="btn btn-dark btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4 mb-3">
                        <div class="card bg-light border-purple">
                            <div class="card-body text-center">
                                <i class="bx bx-bullhorn fs-1 text-purple"></i>
                                <h5 class="mt-2">公告报表</h5>
                                <p class="small text-muted">导出所管辖小区的公告记录</p>
                                <a href="${pageContext.request.contextPath}/manager/export_report?type=notice" class="btn btn-purple btn-sm">导出 CSV</a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="alert alert-info mt-3">
                    <i class="bx bx-info-circle"></i> CSV 文件可直接用 Excel 打开，若中文乱码请使用“数据”->“从文本/CSV”导入并选择 UTF-8 编码。
                </div>
            </div>
        </div>
    </div>
</div>

<style>
    .bg-purple {
        background-color: #6f42c1;
        border-color: #6f42c1;
        color: white;
    }
    .btn-purple {
        background-color: #6f42c1;
        border-color: #6f42c1;
        color: white;
    }
    .btn-purple:hover {
        background-color: #5a32a3;
        border-color: #5a32a3;
    }
</style>

<%@ include file="public_manager_footer.jsp" %>