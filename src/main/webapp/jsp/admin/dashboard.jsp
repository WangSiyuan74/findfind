<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理员仪表盘 - 校园失物招领平台</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <!-- Chart.js -->
    <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
    <!-- 导入统一样式 -->
    <%@ include file="../admin_components/admin_styles.jsp" %>
    <style>
        .stat-card {
            border-radius: 10px;
            padding: 20px;
            margin-bottom: 20px;
            box-shadow: 0 3px 10px rgba(0,0,0,0.08);
            border: 1px solid #e9ecef;
            background: white;
            transition: transform 0.3s;
            min-height: 180px;
            display: flex;
            flex-direction: column;
        }

        .stat-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.1);
        }

        .stat-icon {
            font-size: 2.5rem;
            margin-bottom: 15px;
            opacity: 0.8;
        }

        .chart-container {
            position: relative;
            height: 300px;
            width: 100%;
        }

        .stat-content {
            flex: 1;
        }

        .stat-footer {
            margin-top: auto;
        }
    </style>
</head>
<body class="admin-page">
<!-- 管理员头部 -->
<%@ include file="../admin_components/admin_header.jsp" %>
<!-- 侧边栏 -->
<%@ include file="../admin_components/admin_sidebar.jsp" %>

<div class="admin-wrapper">
    <div class="admin-main-content">
        <!-- 统一标题区域 -->
        <div class="admin-page-title">
            <div class="d-flex justify-content-between align-items-center">
                <div>
                    <h1>
                        <i class="fas fa-tachometer-alt"></i> 管理员仪表盘
                    </h1>
                    <p class="page-subtitle">系统运行状态和数据概览</p>
                </div>
                <div>
                    <span class="badge bg-primary">${today}</span>
                    <button class="btn btn-outline-secondary btn-sm ms-2" onclick="location.reload()">
                        <i class="fas fa-sync-alt"></i> 刷新
                    </button>
                </div>
            </div>
        </div>

        <!-- 欢迎信息 -->
        <div class="alert alert-info mb-4">
            <h5><i class="fas fa-user-shield"></i> 欢迎回来，${adminInfo.username}！</h5>
            <p class="mb-0">您正在管理校园失物招领平台，系统运行时间：${uptime}</p>
        </div>

        <!-- 统计卡片 -->
        <div class="row g-4">
            <div class="col-xl-3 col-md-6">
                <div class="stat-card">
                    <div class="stat-icon text-primary">
                        <i class="fas fa-users"></i>
                    </div>
                    <div class="stat-content">
                        <h3 class="mb-2">${userCount}</h3>
                        <h6 class="text-muted">用户总数</h6>
                    </div>
                    <div class="stat-footer mt-3">
                        <small class="text-success">
                            <i class="fas fa-arrow-up"></i> ${newUsersToday} 今日新增
                        </small>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="stat-card">
                    <div class="stat-icon text-success">
                        <i class="fas fa-box"></i>
                    </div>
                    <div class="stat-content">
                        <h3 class="mb-2">${itemCount}</h3>
                        <h6 class="text-muted">物品总数</h6>
                    </div>
                    <div class="stat-footer mt-3">
                        <small class="text-info">
                            丢失: ${lostCount} | 捡到: ${foundCount}
                        </small>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="stat-card">
                    <div class="stat-icon text-warning">
                        <i class="fas fa-clock"></i>
                    </div>
                    <div class="stat-content">
                        <h3 class="mb-2">${pendingItems}</h3>
                        <h6 class="text-muted">待认领物品</h6>
                    </div>
                    <div class="stat-footer mt-3">
                        <small class="text-warning">
                            <i class="fas fa-exclamation-circle"></i> 需要审核
                        </small>
                    </div>
                </div>
            </div>

            <div class="col-xl-3 col-md-6">
                <div class="stat-card">
                    <div class="stat-icon text-info">
                        <i class="fas fa-search"></i>
                    </div>
                    <div class="stat-content">
                        <h3 class="mb-2">${searchingItems}</h3>
                        <h6 class="text-muted">寻找中物品</h6>
                    </div>
                    <div class="stat-footer mt-3">
                        <small class="text-info">
                            <i class="fas fa-check-circle"></i> 等待确认
                        </small>
                    </div>
                </div>
            </div>
        </div>

        <!-- 图表区域 -->
        <div class="row mt-4">
            <!-- 趋势图 -->
            <div class="col-lg-8">
                <div class="admin-card">
                    <div class="admin-card-header">
                        <h5><i class="fas fa-chart-line me-2"></i> 最近7天趋势</h5>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="trendChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 分类图 -->
            <div class="col-lg-4">
                <div class="admin-card">
                    <div class="admin-card-header">
                        <h5><i class="fas fa-chart-pie me-2"></i> 物品分类分布</h5>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="categoryChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <div class="row mt-4">
            <!-- 状态分布 -->
            <div class="col-lg-6">
                <div class="admin-card">
                    <div class="admin-card-header">
                        <h5><i class="fas fa-chart-bar me-2"></i> 物品状态分布</h5>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="statusChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>

            <!-- 活跃时段 -->
            <div class="col-lg-6">
                <div class="admin-card">
                    <div class="admin-card-header">
                        <h5><i class="fas fa-chart-area me-2"></i> 用户活跃时段</h5>
                    </div>
                    <div class="card-body">
                        <div class="chart-container">
                            <canvas id="hourChart"></canvas>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- 数据表格 -->
        <div class="row mt-4">
            <div class="col-12">
                <div class="admin-card">
                    <div class="admin-card-header">
                        <h5><i class="fas fa-table me-2"></i> 详细数据</h5>
                    </div>
                    <div class="card-body">
                        <div class="row">
                            <!-- 每周数据 -->
                            <div class="col-md-6">
                                <h6>最近7天详细数据</h6>
                                <div class="table-responsive">
                                    <table class="table table-sm">
                                        <thead>
                                        <tr>
                                            <th>日期</th>
                                            <th>新用户</th>
                                            <th>新物品</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <c:forEach var="day" items="${weeklyStats}">
                                            <tr>
                                                <td>${day.date}</td>
                                                <td>${day.userCount}</td>
                                                <td>${day.itemCount}</td>
                                            </tr>
                                        </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>

                            <!-- 分类数据 -->
                            <div class="col-md-6">
                                <h6>物品分类统计</h6>
                                <div class="table-responsive">
                                    <table class="table table-sm">
                                        <thead>
                                        <tr>
                                            <th>分类</th>
                                            <th>数量</th>
                                            <th>占比</th>
                                        </tr>
                                        </thead>
                                        <tbody>
                                        <c:forEach var="cat" items="${categoryStats}">
                                            <tr>
                                                <td>${cat.category}</td>
                                                <td>${cat.count}</td>
                                                <td>
                                                    <c:set var="percentage" value="${cat.count * 100.0 / itemCount}" />
                                                    <div class="progress" style="height: 10px;">
                                                        <div class="progress-bar" role="progressbar"
                                                             style="width: ${percentage}%;"
                                                             aria-valuenow="${percentage}"
                                                             aria-valuemin="0"
                                                             aria-valuemax="100">
                                                        </div>
                                                    </div>
                                                    <small>${percentage}%</small>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Bootstrap JS -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0-alpha1/dist/js/bootstrap.bundle.min.js"></script>
<!-- jQuery -->
<script src="https://code.jquery.com/jquery-3.6.0.min.js"></script>

<script>
    $(document).ready(function() {
        // 解析JSON数据
        const weekDates = ${weekDatesJson};
        const weekUserData = ${weekUserDataJson};
        const weekItemData = ${weekItemDataJson};

        const categoryLabels = ${categoryLabelsJson};
        const categoryData = ${categoryDataJson};
        const categoryColors = ${categoryColorsJson};

        const statusStats = [
            <c:forEach var="status" items="${statusStats}" varStatus="loop">
            {
                status: "${status.status}",
                count: ${status.count}
            }${!loop.last ? ',' : ''}
            </c:forEach>
        ];

        const hourLabels = ${hourLabelsJson};
        const hourData = ${hourDataJson};

        // 1. 趋势图（折线图）
        const trendCtx = document.getElementById('trendChart').getContext('2d');
        new Chart(trendCtx, {
            type: 'line',
            data: {
                labels: weekDates,
                datasets: [
                    {
                        label: '新用户',
                        data: weekUserData,
                        borderColor: '#3498db',
                        backgroundColor: 'rgba(52, 152, 219, 0.1)',
                        fill: true,
                        tension: 0.4
                    },
                    {
                        label: '新物品',
                        data: weekItemData,
                        borderColor: '#2ecc71',
                        backgroundColor: 'rgba(46, 204, 113, 0.1)',
                        fill: true,
                        tension: 0.4
                    }
                ]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'top',
                    }
                },
                scales: {
                    x: {
                        grid: {
                            display: false
                        }
                    },
                    y: {
                        beginAtZero: true,
                        ticks: {
                            font: {
                                size: 11
                            },
                            // 强制显示整数刻度
                            stepSize: 1,
                            // 确保只显示整数
                            callback: function(value) {
                                // 如果是整数才显示
                                return Number.isInteger(value) ? value : '';
                            }}
                    }
                }
            }
        });

        // 2. 分类图（饼图）
        const categoryCtx = document.getElementById('categoryChart').getContext('2d');
        new Chart(categoryCtx, {
            type: 'pie',
            data: {
                labels: categoryLabels,
                datasets: [{
                    data: categoryData,
                    backgroundColor: categoryColors,
                    borderWidth: 2,
                    borderColor: '#fff'
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                plugins: {
                    legend: {
                        position: 'right',
                        labels: {
                            boxWidth: 12,
                            font: {
                                size: 11
                            }
                        }
                    }
                }
            }
        });

        // 3. 状态分布图（柱状图）- 只显示状态名称
        const statusLabels = statusStats.map(s => s.status);
        const statusData = statusStats.map(s => Number(s.count));
        const statusColors = ['#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0', '#9966FF'];

        if (!statusStats || statusStats.length === 0) {
            document.getElementById('statusChart').parentElement.innerHTML =
                '<div class="alert alert-info"><i class="fas fa-info-circle"></i> 暂无状态分布数据</div>';
        } else {
            const statusCtx = document.getElementById('statusChart').getContext('2d');
            new Chart(statusCtx, {
                type: 'bar',
                data: {
                    labels: statusLabels,
                    datasets: [{
                        data: statusData,
                        backgroundColor: statusColors.slice(0, statusLabels.length),
                        borderWidth: 2,
                        borderColor: '#fff'
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            enabled: true,
                            callbacks: {
                                // 只显示状态名称，不显示数量
                                title: function(tooltipItems) {
                                    const dataIndex = tooltipItems[0].dataIndex;
                                    return statusLabels[dataIndex];
                                },
                                label: function() {
                                    return ''; // 空字符串
                                }
                            },
                            // 简化tooltip样式
                            backgroundColor: 'rgba(0, 0, 0, 0.7)',
                            titleFont: { size: 12 },
                            bodyFont: { size: 0 }, // 设置body字体为0来隐藏
                            padding: 8
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            ticks: {
                                callback: function(value) {
                                    return Number.isInteger(value) ? value : '';
                                }
                            }
                        }
                    }
                }
            });
        }

        // 4. 活跃时段图（面积图）
        const hourCtx = document.getElementById('hourChart').getContext('2d');
        new Chart(hourCtx, {
            type: 'line',
            data: {
                labels: Array.from(hourLabels),
                datasets: [{
                    label: '活跃用户',
                    data: Array.from(hourData),
                    borderColor: '#9b59b6',
                    backgroundColor: 'rgba(155, 89, 182, 0.2)',
                    fill: true,
                    tension: 0.4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                scales: {
                    x: {
                        grid: {
                            display: false
                        }
                    },
                    y: {
                        beginAtZero: true
                    }
                }
            }
        });

        // 添加简单的动画效果
        $('.stat-card').each(function(i) {
            $(this).delay(i * 100).animate({ opacity: 1 }, 300);
        });
    });
</script>
</body>
</html>