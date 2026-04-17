</div> <!-- 结束 page-content -->
</div> <!-- 结束 page-wrapper -->
<div class="overlay toggle-icon"></div>
<!--end overlay-->
<!--Start Back To Top Button-->
<a href="javaScript:;" class="back-to-top"><i class='bx bxs-up-arrow-alt'></i></a>
<!--End Back To Top Button-->
<footer class="page-footer">
    <p class="mb-0">Copyright © <%= new java.text.SimpleDateFormat("yyyy").format(new java.util.Date()) %> 理性物业管理系统 - 系统管理平台. All right reserved.</p>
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
            if ($(this).attr('href') === 'admin_home.jsp') {
                $(this).addClass('active');
                $(this).parents('li').addClass('mm-active');
            }
        });

        // 更新服务器时间
        function updateServerTime() {
            const now = new Date();
            const timeString = now.getHours().toString().padStart(2, '0') + ':' +
                now.getMinutes().toString().padStart(2, '0') + ':' +
                now.getSeconds().toString().padStart(2, '0');
            $('.server-time').text(timeString);
        }

        setInterval(updateServerTime, 1000);
        updateServerTime();

        // 进度圈样式
        $('.progress-circle').each(function() {
            var value = $(this).data('value');
            var left = $(this).find('.progress-left .progress-bar');
            var right = $(this).find('.progress-right .progress-bar');
            var valueText = $(this).find('.progress-value');

            if (value <= 50) {
                right.css('transform', 'rotate(' + (value * 3.6) + 'deg)');
            } else {
                right.css('transform', 'rotate(180deg)');
                left.css('transform', 'rotate(' + ((value - 50) * 3.6) + 'deg)');
            }
        });
    });
</script>
<style>
    .progress-circle {
        width: 100px;
        height: 100px;
        line-height: 100px;
        background: none;
        margin: 0 auto;
        box-shadow: none;
        position: relative;
    }
    .progress-circle:after {
        content: "";
        width: 100%;
        height: 100%;
        border-radius: 50%;
        border: 10px solid #f2f2f2;
        position: absolute;
        top: 0;
        left: 0;
    }
    .progress-circle > span {
        width: 50%;
        height: 100%;
        overflow: hidden;
        position: absolute;
        top: 0;
        z-index: 1;
    }
    .progress-circle .progress-left {
        left: 0;
    }
    .progress-circle .progress-bar {
        width: 100%;
        height: 100%;
        background: none;
        border-width: 10px;
        border-style: solid;
        position: absolute;
        top: 0;
        border-color: #14abef;
    }
    .progress-circle .progress-left .progress-bar {
        left: 100%;
        border-top-right-radius: 50px;
        border-bottom-right-radius: 50px;
        border-left: 0;
        -webkit-transform-origin: center left;
        transform-origin: center left;
    }
    .progress-circle .progress-right .progress-bar {
        left: -100%;
        border-top-left-radius: 50px;
        border-bottom-left-radius: 50px;
        border-right: 0;
        -webkit-transform-origin: center right;
        transform-origin: center right;
    }
    .progress-circle .progress-value {
        display: flex;
        border-radius: 50%;
        font-size: 24px;
        text-align: center;
        line-height: 20px;
        align-items: center;
        justify-content: center;
        height: 100%;
        font-weight: 600;
        color: #495057;
    }
    .progress-circle .progress-value div {
        margin-top: 10px;
    }
    .progress-circle .progress-value span {
        font-size: 12px;
        text-transform: uppercase;
    }
</style>
</body>
</html>
<%@ page pageEncoding="UTF-8" %>
