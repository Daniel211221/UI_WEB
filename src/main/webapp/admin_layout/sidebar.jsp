<%@ page pageEncoding="UTF-8" %>
<style>
    .sidebar { width: 250px; height: 100vh; position: fixed; background: #212529; color: white; padding-top: 20px; }
    .sidebar .nav-link { color: rgba(255,255,255,0.8); margin: 5px 15px; border-radius: 5px; transition: 0.3s; }
    .sidebar .nav-link:hover { background: rgba(255,255,255,0.1); color: white; }
    .sidebar .nav-link.active { background: #0d6efd !important; color: white !important; }
    .sidebar-brand { padding: 0 25px 20px; border-bottom: 1px solid #343a40; margin-bottom: 20px; }
</style>

<div class="sidebar">
    <div class="sidebar-brand text-center">
        <h3 class="fw-bold text-white m-0">TECHNOMOUS</h3>
    </div>

    <ul class="nav flex-column">
        <li class="nav-item">
            <a href="admin" class="nav-link ${param.active == 'dashboard' ? 'active' : ''}">
                <i class="bi bi-speedometer2 me-2"></i> Tổng quan
            </a>
        </li>
        <li class="nav-item">
            <a href="admin-orders" class="nav-link ${param.active == 'orders' ? 'active' : ''}">
                <i class="bi bi-cart-check me-2"></i> Quản lý đơn hàng
            </a>
        </li>
        <li class="nav-item">
            <a href="admin-products" class="nav-link ${param.active == 'products' ? 'active' : ''}">
                <i class="bi bi-box-seam me-2"></i> Quản lý sản phẩm
            </a>
        </li>
        <li class="nav-item">
            <a href="admin-users" class="nav-link ${param.active == 'users' ? 'active' : ''}">
                <i class="bi bi-people me-2"></i> Khách hàng
            </a>
        </li>
        <li class="nav-item">
            <a href="admin-slider" class="nav-link ${param.active == 'slider' ? 'active' : ''}">
                <i class="bi bi-images me-2"></i> Quản lý Slider
            </a>
        </li>
        <hr class="mx-3 border-secondary">
        <li class="nav-item">
            <a href="home" class="nav-link text-warning">
                <i class="bi bi-house-door me-2"></i> Về trang mua hàng
            </a>
        </li>
    </ul>
</div>