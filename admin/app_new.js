const API_BASE = 'http://localhost:4000/api';

// State
let currentPage = 'overview';
let currentData = [];

// Initialize
document.addEventListener('DOMContentLoaded', () => {
    setupNavigation();
    loadPage('overview');
});

// Navigation
function setupNavigation() {
    // Handle nav-item clicks
    document.querySelectorAll('.nav-item').forEach(item => {
        item.addEventListener('click', (e) => {
            if (!item.closest('.nav-group')) {
                e.preventDefault();
                const page = item.dataset.page;
                
                // Update active state
                document.querySelectorAll('.nav-item').forEach(nav => nav.classList.remove('active'));
                document.querySelectorAll('.nav-subitem').forEach(nav => nav.classList.remove('active'));
                item.classList.add('active');
                
                // Load page
                loadPage(page);
            }
        });
    });
    
    // Handle nav-subitem clicks
    document.querySelectorAll('.nav-subitem').forEach(item => {
        item.addEventListener('click', (e) => {
            e.preventDefault();
            const page = item.dataset.page;
            
            // Update active state
            document.querySelectorAll('.nav-item').forEach(nav => nav.classList.remove('active'));
            document.querySelectorAll('.nav-subitem').forEach(nav => nav.classList.remove('active'));
            item.classList.add('active');
            item.closest('.nav-group')?.querySelector('.nav-item')?.classList.add('active');
            
            // Load page
            loadPage(page);
        });
    });
}

// Page Routing
function loadPage(page) {
    currentPage = page;
    const title = document.getElementById('page-title');

    const titles = {
        overview: 'Tổng quan',
        tours: 'Quản lý Tours',
        'tour-bookings': 'Danh sách Đặt Tour',
        hotels: 'Quản lý Khách sạn',
        'hotel-bookings': 'Đặt Khách sạn',
        homestays: 'Quản lý Homestay',
        'homestay-bookings': 'Đặt Homestay',
        motels: 'Quản lý Nhà nghỉ',
        'motel-bookings': 'Đặt Nhà nghỉ',
        lodgings: 'Quản lý Khách sạn',
        'lodging-bookings': 'Đặt Khách sạn',
        flights: 'Quản lý Chuyến bay',
        'flight-bookings': 'Đặt Chuyến bay',
        deals: 'Quản lý Ưu đãi',
        users: 'Quản lý Người dùng'
    };

    title.textContent = titles[page] || page;

    // Route to appropriate render function (defined in module files)
    switch(page) {
        case 'overview':
            renderOverview();
            break;
        case 'tours':
            renderTours();
            break;
        case 'tour-bookings':
            renderTourBookings();
            break;
        case 'hotels':
            renderHotels();
            break;
        case 'hotel-bookings':
            renderHotelBookings();
            break;
        case 'homestays':
            renderHomestays();
            break;
        case 'homestay-bookings':
            renderHomestayBookings();
            break;
        case 'motels':
            renderMotels();
            break;
        case 'motel-bookings':
            renderMotelBookings();
            break;
        case 'lodgings':
            renderLodgings();
            break;
        case 'lodging-bookings':
            renderLodgingBookings();
            break;
        case 'flights':
            renderFlights();
            break;
        case 'flight-bookings':
            renderFlightBookings();
            break;
        case 'deals':
            renderDeals();
            break;
        case 'users':
            renderUsers();
            break;
    }
}

// Overview Page
async function renderOverview() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';

    try {
        const [tours, lodgings, flights, bookings] = await Promise.all([
            fetch(`${API_BASE}/tours`).then(r => r.json()),
            fetch(`${API_BASE}/lodgings`).then(r => r.json()),
            fetch(`${API_BASE}/flights`).then(r => r.json()),
            fetch(`${API_BASE}/bookings`).then(r => r.json()).catch(() => [])
        ]);

        content.innerHTML = `
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="icon">🗺️</div>
                    <div class="label">Tổng số Tours</div>
                    <div class="value">${tours.length || 0}</div>
                </div>
                <div class="stat-card">
                    <div class="icon">🏨</div>
                    <div class="label">Khách sạn</div>
                    <div class="value">${lodgings.length || 0}</div>
                </div>
                <div class="stat-card">
                    <div class="icon">✈️</div>
                    <div class="label">Chuyến bay</div>
                    <div class="value">${flights.length || 0}</div>
                </div>
                <div class="stat-card">
                    <div class="icon">📋</div>
                    <div class="label">Đặt chỗ</div>
                    <div class="value">${bookings.length || 0}</div>
                </div>
            </div>
            <div class="table-container">
                <div class="table-header">
                    <h2>Đặt chỗ gần đây</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt chỗ</th>
                            <th>Loại</th>
                            <th>Người đặt</th>
                            <th>Ngày</th>
                            <th>Trạng thái</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.slice(0,10).map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.type || 'N/A'}</td>
                                <td>${b.userName || 'N/A'}</td>
                                <td>${formatDate(b.createdAt)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                            </tr>
                        `).join('') || '<tr><td colspan="5" class="empty-state">Chưa có đặt chỗ nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Booking Pages (Stubs - to be implemented)
async function renderTourBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';

    try {
        // Lấy danh sách đặt tour (fallback rỗng nếu lỗi)
        const bookings = await fetch(`${API_BASE}/tour-bookings`).then(r => r.ok ? r.json() : []).catch(() => []);
        currentData = bookings;

        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Tour</h2>
                    <div style="display:flex; gap:8px; align-items:center;">
                        <input id="tourBookingSearch" type="text" placeholder="Tìm khách / tour" style="padding:8px 12px; border:1px solid #ddd; border-radius:4px; width:220px;">
                    </div>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Tour</th>
                            <th>Khách hàng</th>
                            <th>Ngày đặt</th>
                            <th>Số người</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody id="tourBookingsTbody">
                        ${bookings.length ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.tourTitle || b.tourName || b.tourId || 'N/A'}</td>
                                <td>${b.guestName || b.customerName || b.userName || 'N/A'}</td>
                                <td>${formatDate(b.bookingDate || b.createdAt)}</td>
                                <td>${b.numberOfGuests || b.numberOfPeople || b.guests || 1}</td>
                                <td>${formatPrice(b.totalPrice || b.amount || 0)}</td>
                                <td><span class="status ${b.status || 'pending'}">${getStatusText(b.status || 'pending')}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewTourBooking('${b.id}')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="8" class="empty-state">Chưa có đặt tour nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;

        // Tìm kiếm nhanh
        const searchInput = document.getElementById('tourBookingSearch');
        searchInput?.addEventListener('input', () => {
            const q = searchInput.value.toLowerCase();
            const tbody = document.getElementById('tourBookingsTbody');
            tbody.querySelectorAll('tr').forEach(row => {
                const text = row.textContent.toLowerCase();
                row.style.display = text.includes(q) ? '' : 'none';
            });
        });
    } catch (err) {
        console.error('Load tour bookings error:', err);
        content.innerHTML = `<div class="empty-state">Lỗi tải dữ liệu: ${err.message}</div>`;
    }
}

function viewTourBooking(id) {
    const booking = currentData.find(b => String(b.id) === String(id));
    if (!booking) { alert('Không tìm thấy đặt tour'); return; }
    showModal('tour-booking-detail', 'Chi tiết Đặt Tour', `
        <div class="detail-content">
            <h3 style="margin-top:0;">Đặt Tour #${booking.id}</h3>
            <p><strong>Tour:</strong> ${booking.tourTitle || booking.tourName || booking.tourId || 'N/A'}</p>
            <p><strong>Khách hàng:</strong> ${booking.guestName || booking.customerName || booking.userName || 'N/A'}</p>
            ${booking.guestEmail ? `<p><strong>Email:</strong> ${booking.guestEmail}</p>` : ''}
            ${booking.guestPhone ? `<p><strong>Số ĐT:</strong> ${booking.guestPhone}</p>` : ''}
            <p><strong>Ngày đặt:</strong> ${formatDate(booking.bookingDate || booking.createdAt)}</p>
            <p><strong>Số người:</strong> ${booking.numberOfGuests || booking.numberOfPeople || booking.guests || 1}</p>
            <p><strong>Tổng tiền:</strong> ${formatPrice(booking.totalPrice || booking.amount || 0)}</p>
            <p><strong>Trạng thái:</strong> <span class="status ${booking.status || 'pending'}">${getStatusText(booking.status || 'pending')}</span></p>
            ${booking.notes ? `<p><strong>Ghi chú:</strong> ${booking.notes}</p>` : ''}
        </div>
        <div class="modal-footer" style="margin-top:16px;">
            <button class="btn-secondary" onclick="closeModal()">Đóng</button>
        </div>
    `);
}

function renderHotelBookings() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}

function renderHomestayBookings() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}

function renderMotelBookings() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}

function renderLodgings() {
    renderHotels(); // Alias
}

function renderLodgingBookings() {
    renderHotelBookings(); // Alias
}

function renderFlightBookings() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}

function renderDeals() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}

function renderUsers() {
    document.getElementById('content').innerHTML = '<div class="empty-state">Chức năng đang phát triển</div>';
}
