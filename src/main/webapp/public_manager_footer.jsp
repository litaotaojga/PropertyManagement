</div> <!-- 结束 page-content -->
</div> <!-- 结束 page-wrapper -->
<!--start overlay-->
<div class="overlay toggle-icon"></div>
<!--end overlay-->
<!--Start Back To Top Button-->
<a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
<!--End Back To Top Button-->
<footer class="page-footer">
    <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 物业管理平台. All right reserved.</p>
</footer>
</div> <!-- 结束 wrapper -->

<!-- Bootstrap JS -->
<script src="${pageContext.request.contextPath}/assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="${pageContext.request.contextPath}/assets/js/jquery.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="${pageContext.request.contextPath}/assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<script src="${pageContext.request.contextPath}/assets/plugins/chartjs/js/Chart.min.js"></script>
<!--app JS-->
<script src="${pageContext.request.contextPath}/assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === '${pageContext.request.contextPath}/manager_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 初始化费用图表（原为工作台所用，保留；其他页面若不需要可忽略）
        var ctx = document.getElementById('feeChart');
        if (ctx) {
            ctx = ctx.getContext('2d');
            var feeChart = new Chart(ctx, {
                type: 'bar',
                data: {
                    labels: ['物业费', '水电费', '停车费', '维修费', '其他费用'],
                    datasets: [{
                        label: '应收金额',
                        data: [65000, 28000, 15000, 12000, 5800],
                        backgroundColor: [
                            'rgba(54, 162, 235, 0.7)',
                            'rgba(75, 192, 192, 0.7)',
                            'rgba(255, 206, 86, 0.7)',
                            'rgba(153, 102, 255, 0.7)',
                            'rgba(255, 159, 64, 0.7)'
                        ],
                        borderColor: [
                            'rgba(54, 162, 235, 1)',
                            'rgba(75, 192, 192, 1)',
                            'rgba(255, 206, 86, 1)',
                            'rgba(153, 102, 255, 1)',
                            'rgba(255, 159, 64, 1)'
                        ],
                        borderWidth: 1
                    }]
                },
                options: {
                    responsive: true,
                    plugins: {
                        legend: {
                            display: false
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return '¥' + value;
                                }
                            }
                        }
                    }
                }
            });
        }

        // 待办事项操作
        $('.form-check-input').change(function() {
            if ($(this).is(':checked')) {
                $(this).next('label').addClass('text-decoration-line-through text-muted');
            } else {
                $(this).next('label').removeClass('text-decoration-line-through text-muted');
            }
        });

        window.clearCompleted = function() {
            $('.form-check-input:checked').each(function() {
                $(this).closest('.d-flex').remove();
            });
        };

        // 修复 PerfectScrollbar 初始化错误（如果元素存在）
        if ($('.sidebar-wrapper').length) {
            new PerfectScrollbar('.sidebar-wrapper');
        }
    });
</script>
</body>
</html>
<%@ page pageEncoding="UTF-8" %>