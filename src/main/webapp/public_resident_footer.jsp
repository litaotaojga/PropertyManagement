</div>
</div>
<!--end page wrapper -->
<!--start overlay-->
<div class="overlay toggle-icon"></div>
<!--end overlay-->
<!--Start Back To Top Button-->
<a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
<!--End Back To Top Button-->
<footer class="page-footer">
    <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 住户服务平台. All right reserved.</p>
</footer>
</div>
<!--end wrapper-->
<!-- Bootstrap JS -->
<script src="./assets/js/bootstrap.bundle.min.js"></script>
<!--plugins-->
<script src="./assets/js/jquery.min.js"></script>
<script src="./assets/plugins/simplebar/js/simplebar.min.js"></script>
<script src="./assets/plugins/metismenu/js/metisMenu.min.js"></script>
<script src="./assets/plugins/perfect-scrollbar/js/perfect-scrollbar.js"></script>
<!--app JS-->
<script src="./assets/js/app.js"></script>
<script>
    $(document).ready(function () {
        // 侧边栏激活当前页面
        $('#menu li a').each(function () {
            if ($(this).attr('href') === 'resident_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 更新通知数量
        function updateNotificationCount() {
            const unreadCount = 2; // 这里应该从服务器获取
            const notificationCountEl = document.getElementById('notification-count');
            notificationCountEl.textContent = unreadCount;
            if (unreadCount === 0) {
                notificationCountEl.style.display = 'none';
            } else {
                notificationCountEl.style.display = 'inline';
            }
        }

        // 模拟实时数据更新
        function updateRealTimeData() {
            // 这里应该是从服务器获取实时数据的AJAX请求
            // 暂时使用模拟数据
            const now = new Date();
            const timeString = now.getHours().toString().padStart(2, '0') + ':' +
                now.getMinutes().toString().padStart(2, '0') + ':' +
                now.getSeconds().toString().padStart(2, '0');

            // 更新重要提醒
            const feeDeadline = new Date();
            feeDeadline.setDate(feeDeadline.getDate() + 3); // 3天后截止
            document.getElementById('feeDeadline').textContent =
                (feeDeadline.getMonth() + 1).toString().padStart(2, '0') + '-' +
                feeDeadline.getDate().toString().padStart(2, '0');
        }

        // 初始化
        updateNotificationCount();
        updateRealTimeData();

        // 每30秒更新一次数据
        setInterval(updateRealTimeData, 30000);

        // 服务卡片悬停效果
        $('.service-card').hover(
            function() {
                $(this).css('transform', 'translateY(-5px)');
            },
            function() {
                $(this).css('transform', 'translateY(0)');
            }
        );

        // 快速操作卡片悬停效果
        $('.quick-action-card').hover(
            function() {
                $(this).css('transform', 'translateY(-5px)');
            },
            function() {
                $(this).css('transform', 'translateY(0)');
            }
        );
    });
</script>
</body>
</html>
<%@ page pageEncoding="UTF-8" %>