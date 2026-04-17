<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="public_admin_header.jsp" %>
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>
<div class="row">
    <div class="col-xl-12 mx-auto">
        <div class="card">
            <div class="card-body">
                <div class="d-flex align-items-center justify-content-between mb-3">
                    <h5 class="mb-0">系统参数配置</h5>
                    <button id="refreshBtn" class="btn btn-primary btn-sm">
                        <i class="bx bx-refresh"></i> 刷新
                    </button>
                </div>
                <hr>

                <div id="configTableContainer">
                    <div class="text-center py-5">
                        <div class="spinner-border text-primary" role="status">
                            <span class="visually-hidden">加载中...</span>
                        </div>
                        <p class="mt-2">正在加载参数列表...</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- 编辑模态框（美化版） -->
<div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg">
        <div class="modal-content border-0 shadow-lg">
            <div class="modal-header bg-light border-0">
                <h5 class="modal-title">
                    <i class="bx bx-edit-alt me-2"></i>编辑参数
                </h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" id="editId">

                <!-- 参数名称（只读） -->
                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        <i class="bx bx-tag me-1"></i>参数名称
                    </label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bx bx-cog text-muted"></i></span>
                        <input type="text" class="form-control bg-light" id="editName" readonly>
                    </div>
                </div>

                <!-- 参数键（只读，新增） -->
                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        <i class="bx bx-key me-1"></i>参数键
                    </label>
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bx bx-code-curly text-muted"></i></span>
                        <input type="text" class="form-control bg-light" id="editKey" readonly>
                    </div>
                </div>

                <!-- 参数值（可编辑） -->
                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        <i class="bx bx-edit me-1"></i>参数值
                    </label>
                    <textarea class="form-control" id="editValue" rows="4" placeholder="请输入参数值"></textarea>
                    <div class="form-text">支持多行文本，修改后点击保存即可生效。</div>
                </div>

                <!-- 描述（只读） -->
                <div class="mb-3">
                    <label class="form-label fw-semibold">
                        <i class="bx bx-info-circle me-1"></i>描述
                    </label>
                    <textarea class="form-control bg-light" id="editDesc" readonly rows="2"></textarea>
                </div>
            </div>
            <div class="modal-footer bg-light border-0">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                    <i class="bx bx-x me-1"></i>取消
                </button>
                <button type="button" class="btn btn-primary" id="saveBtn">
                    <i class="bx bx-save me-1"></i>保存
                </button>
            </div>
        </div>
    </div>
</div>

<script>
    let configData = [];

    // 渲染表格
    function renderTable(data) {
        let html = '<div class="table-responsive">' +
            '<table class="table table-bordered table-hover align-middle">' +
            '<thead class="table-light">' +
            '<tr>' +
            '<th>参数名称</th>' +
            '<th>参数键</th>' +
            '<th>参数值</th>' +
            '<th>类型</th>' +
            '<th>描述</th>' +
            '<th style="width: 80px">操作</th>' +
            '</tr>' +
            '</thead><tbody>';

        for (let i = 0; i < data.length; i++) {
            let item = data[i];
            html += '<tr>' +
                '<td>' + escapeHtml(item.config_name) + '</td>' +
                '<td><code>' + escapeHtml(item.config_key) + '</code></td>' +
                '<td>' + escapeHtml(item.config_value) + '</td>' +
                '<td>' + escapeHtml(item.config_type) + '</td>' +
                '<td>' + escapeHtml(item.description) + '</td>' +
                '<td><button class="btn btn-sm btn-outline-primary edit-btn" data-id="' + item.id + '">编辑</button></td>' +
                '</tr>';
        }
        html += '</tbody></table></div>';
        $('#configTableContainer').html(html);

        // 绑定编辑按钮事件（美化版：填充参数键并自动聚焦）
        $('.edit-btn').click(function() {
            let id = $(this).data('id');
            let item = configData.find(c => c.id == id);
            if (item) {
                $('#editId').val(item.id);
                $('#editName').val(item.config_name);
                $('#editKey').val(item.config_key);          // 填充参数键
                $('#editValue').val(item.config_value);
                $('#editDesc').val(item.description);
                $('#editModal').modal('show');
                // 自动聚焦到参数值文本框
                setTimeout(() => $('#editValue').focus(), 500);
            }
        });
    }

    // 简单的转义防止XSS
    function escapeHtml(str) {
        if (!str) return '';
        return str.replace(/[&<>]/g, function(m) {
            if (m === '&') return '&amp;';
            if (m === '<') return '&lt;';
            if (m === '>') return '&gt;';
            return m;
        });
    }

    // 加载数据
    function loadConfig() {
        $.ajax({
            url: '${pageContext.request.contextPath}/admin/system_config',
            type: 'GET',
            dataType: 'json',
            success: function(data) {
                if (data.error) {
                    $('#configTableContainer').html('<div class="alert alert-danger">加载失败: ' + data.error + '</div>');
                    return;
                }
                configData = data;
                renderTable(data);
            },
            error: function(xhr, status, error) {
                $('#configTableContainer').html('<div class="alert alert-danger">请求失败: ' + error + '</div>');
            }
        });
    }

    // 保存编辑（增加 loading 效果）
    function saveConfig(id, value) {
        const $saveBtn = $('#saveBtn');
        const originalText = $saveBtn.html();
        // 显示 loading 状态
        $saveBtn.html('<span class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>保存中...').prop('disabled', true);

        $.ajax({
            url: '${pageContext.request.contextPath}/admin/system_config',
            type: 'POST',
            contentType: 'application/json',
            data: JSON.stringify({ id: id, value: value }),
            dataType: 'json',
            success: function(res) {
                if (res.success) {
                    $('#editModal').modal('hide');
                    loadConfig(); // 重新加载列表
                } else {
                    alert('保存失败: ' + (res.message || '未知错误'));
                }
            },
            error: function() {
                alert('网络错误，请重试');
            },
            complete: function() {
                // 恢复按钮状态
                $saveBtn.html(originalText).prop('disabled', false);
            }
        });
    }

    $(document).ready(function() {
        loadConfig();

        $('#refreshBtn').click(function() {
            loadConfig();
        });

        $('#saveBtn').click(function() {
            let id = $('#editId').val();
            let value = $('#editValue').val();
            if (!id) return;
            saveConfig(id, value);
        });
    });
</script>

<style>
    /* 可添加一些微调样式 */
    .table code {
        background-color: #f8f9fa;
        padding: 2px 4px;
        border-radius: 4px;
    }

    /* 美化模态框输入框聚焦效果 */
    .modal-content .form-control:focus {
        border-color: #86b7fe;
        box-shadow: 0 0 0 0.25rem rgba(13, 110, 253, 0.25);
    }

    /* 只读字段背景色更柔和 */
    .modal-content .bg-light {
        background-color: #f8f9fa !important;
    }

    /* 调整按钮圆角 */
    .modal-content .btn {
        border-radius: 20px;
        padding-left: 1rem;
        padding-right: 1rem;
    }
</style>

<%@ include file="public_admin_footer.jsp" %>