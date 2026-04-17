<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.*, com.gzsz.util.DBUtil" %>
<%
    Integer communityId = (Integer) session.getAttribute("communityId");
    if (communityId == null) {
        response.sendRedirect("manager_home.jsp");
        return;
    }
    List<Map<String, Object>> houses = DBUtil.getHousesWithOwnerByCommunity(communityId);
    request.setAttribute("houses", houses);

    // 获取单价用于前端显示
    double waterPrice = DBUtil.getWaterPrice();
    double electricityPrice = DBUtil.getElectricityPrice();
%>
<%@ include file="public_manager_header_new.jsp" %>

<div class="container-fluid">
    <div class="row mb-3">
        <div class="col-md-8">
            <h4>收费管理 - 生成费用账单</h4>
        </div>
        <div class="col-md-4 text-end">
            <a href="manager_fee_list.jsp" class="btn btn-outline-secondary">
                <i class="bx bx-list-ul"></i> 账单列表
            </a>
        </div>
    </div>

    <% if (request.getAttribute("error") != null) { %>
    <div class="alert alert-danger alert-dismissible fade show" role="alert">
        <i class="bx bx-error-circle"></i> <%= request.getAttribute("error") %>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% } %>
    <% if (request.getAttribute("success") != null) { %>
    <div class="alert alert-success alert-dismissible fade show" role="alert">
        <i class="bx bx-check-circle"></i> <%= request.getAttribute("success") %>
        <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
    </div>
    <% } %>

    <div class="card">
        <div class="card-header">新增费用账单</div>
        <div class="card-body">
            <form id="feeForm" action="ManagerFeeCollectServlet" method="post" class="needs-validation" novalidate>
                <input type="hidden" name="action" value="addFee">

                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label required-field">选择房屋（业主）</label>
                        <select class="form-select" name="houseId" required>
                            <option value="">请选择房屋</option>
                            <% for (Map<String, Object> house : houses) {
                                String building = (String) house.get("buildingNo");
                                String unit = (String) house.get("unitNo");
                                String room = (String) house.get("roomNo");
                                String roomFull = building;
                                if (unit != null && !unit.isEmpty()) roomFull += unit + "单元";
                                roomFull += room + "室";
                            %>
                            <option value="<%= house.get("houseId") %>">
                                【ID <%= house.get("houseId") %>】 <%= roomFull %> - 业主：<%= house.get("ownerName") %>（<%= house.get("ownerPhone") %>）
                            </option>
                            <% } %>
                        </select>
                        <small class="text-muted">仅显示已办理入住的房屋</small>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label required-field">费用类型</label>
                        <select class="form-select" name="paymentType" id="paymentType" required>
                            <option value="">请选择</option>
                            <option value="property">物业费</option>
                            <option value="water">水费</option>
                            <option value="electricity">电费</option>
                            <option value="maintenance">维修费</option>
                            <option value="parking">停车费</option>
                        </select>
                    </div>

                    <!-- 用量输入区域（仅水费/电费显示） -->
                    <div id="usageDiv" class="col-md-4" style="display:none;">
                        <label class="form-label required-field" id="usageLabel">用水量（吨）</label>
                        <div class="input-group">
                            <input type="number" class="form-control" id="usage" name="usage" step="0.01" min="0.01">
                            <span class="input-group-text" id="usageUnit">吨</span>
                        </div>
                        <small class="text-muted" id="priceHint"></small>
                    </div>

                    <!-- 金额输入区域（物业费/维修费/停车费显示） -->
                    <div id="amountDiv" class="col-md-4">
                        <label class="form-label required-field">金额（元）</label>
                        <input type="number" class="form-control" id="amount" name="amount" step="0.01" min="0.01">
                    </div>

                    <!-- 账单月份（仅水费/电费需要） -->
                    <div id="billMonthDiv" class="col-md-4" style="display:none;">
                        <label class="form-label required-field">账单月份</label>
                        <input type="month" class="form-control" id="billMonth" name="billMonth">
                        <small class="text-muted">格式：YYYY-MM</small>
                    </div>

                    <div class="col-md-4">
                        <label class="form-label required-field">费用开始日期</label>
                        <input type="date" class="form-control" name="periodStart" id="periodStart" required>
                    </div>
                    <div class="col-md-4">
                        <label class="form-label required-field">费用结束日期</label>
                        <input type="date" class="form-control" name="periodEnd" id="periodEnd" required>
                    </div>
                </div>

                <div class="mt-4 text-end">
                    <button type="reset" class="btn btn-secondary">重置</button>
                    <button type="submit" class="btn btn-primary ms-2">生成账单</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
    // 单价配置
    const waterPrice = <%= waterPrice %>;
    const electricityPrice = <%= electricityPrice %>;

    $(document).ready(function() {
        // 监听费用类型变化
        $('#paymentType').change(function() {
            var type = $(this).val();
            if (type === 'water') {
                $('#usageDiv').show();
                $('#billMonthDiv').show();
                $('#amountDiv').hide();
                $('#amount').removeAttr('required');
                $('#usageLabel').text('用水量（吨）');
                $('#usageUnit').text('吨');
                $('#priceHint').text('当前水费单价：' + waterPrice + ' 元/吨');
                $('#usage').attr('required', true);
                $('#billMonth').attr('required', true);
                // 清空金额输入
                $('#amount').val('');
                // 自动计算金额
                calculateAmount();
            } else if (type === 'electricity') {
                $('#usageDiv').show();
                $('#billMonthDiv').show();
                $('#amountDiv').hide();
                $('#amount').removeAttr('required');
                $('#usageLabel').text('用电量（度）');
                $('#usageUnit').text('度');
                $('#priceHint').text('当前电费单价：' + electricityPrice + ' 元/度');
                $('#usage').attr('required', true);
                $('#billMonth').attr('required', true);
                $('#amount').val('');
                calculateAmount();
            } else if (type === 'property' || type === 'maintenance' || type === 'parking') {
                $('#usageDiv').hide();
                $('#billMonthDiv').hide();
                $('#amountDiv').show();
                $('#amount').attr('required', true);
                $('#usage').removeAttr('required');
                $('#billMonth').removeAttr('required');
                // 清空用量
                $('#usage').val('');
            } else {
                $('#usageDiv').hide();
                $('#billMonthDiv').hide();
                $('#amountDiv').show();
                $('#amount').attr('required', true);
                $('#usage').removeAttr('required');
                $('#billMonth').removeAttr('required');
            }
        });

        // 监听用量输入，自动计算金额
        $('#usage').on('input', function() {
            calculateAmount();
        });

        function calculateAmount() {
            var type = $('#paymentType').val();
            var usage = parseFloat($('#usage').val());
            if ((type === 'water' || type === 'electricity') && !isNaN(usage) && usage > 0) {
                var price = (type === 'water') ? waterPrice : electricityPrice;
                var amount = (usage * price).toFixed(2);
                $('#amount').val(amount);
            } else {
                $('#amount').val('');
            }
        }

        // 设置默认日期：开始日期为当月第一天，结束日期为当月最后一天
        var now = new Date();
        var firstDay = new Date(now.getFullYear(), now.getMonth(), 1);
        var lastDay = new Date(now.getFullYear(), now.getMonth() + 1, 0);
        $('#periodStart').val(formatDate(firstDay));
        $('#periodEnd').val(formatDate(lastDay));

        function formatDate(date) {
            var year = date.getFullYear();
            var month = (date.getMonth() + 1).toString().padStart(2, '0');
            var day = date.getDate().toString().padStart(2, '0');
            return year + '-' + month + '-' + day;
        }

        // 表单提交前验证
        $('#feeForm').on('submit', function(e) {
            var type = $('#paymentType').val();
            if (type === 'water' || type === 'electricity') {
                var usage = $('#usage').val();
                if (!usage || parseFloat(usage) <= 0) {
                    alert('请输入有效的用量');
                    $('#usage').focus();
                    e.preventDefault();
                    return false;
                }
                var billMonth = $('#billMonth').val();
                if (!billMonth) {
                    alert('请选择账单月份');
                    $('#billMonth').focus();
                    e.preventDefault();
                    return false;
                }
                // 确保金额已计算
                var amount = $('#amount').val();
                if (!amount || parseFloat(amount) <= 0) {
                    calculateAmount();
                }
            } else if (type === 'property' || type === 'maintenance' || type === 'parking') {
                var amount = $('#amount').val();
                if (!amount || parseFloat(amount) <= 0) {
                    alert('请输入金额');
                    $('#amount').focus();
                    e.preventDefault();
                    return false;
                }
            }
            return true;
        });
    });
</script>

<%@ include file="public_manager_footer.jsp" %>