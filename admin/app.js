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

function loadPage(page) {
    currentPage = page;
    const title = document.getElementById('page-title');
    const content = document.getElementById('content');

    const titles = {
        overview: 'Tổng quan',
        tours: 'Quản lý Tours',
        'tour-bookings': 'Đặt Tour',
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
        console.log('Fetching overview data...');
        const [tours, lodgings, flights, bookings] = await Promise.all([
            fetch(`${API_BASE}/tours`).then(r => r.json()),
            fetch(`${API_BASE}/lodgings`).then(r => r.json()),
            fetch(`${API_BASE}/flights`).then(r => r.json()),
            fetch(`${API_BASE}/bookings`).then(r => r.json()).catch(() => [])
        ]);
        console.log('Overview data:', { tours: tours.length, lodgings: lodgings.length, flights: flights.length });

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

// Flights Page
async function renderFlights() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const flights = await fetch(`${API_BASE}/flights`).then(r => r.json());
        currentData = flights;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Chuyến bay</h2>
                    <button class="btn-primary" onclick="openFlightModal()">
                        <span>+</span>
                        Thêm Chuyến bay
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Số hiệu</th>
                            <th>Hãng</th>
                            <th>Tuyến bay</th>
                            <th>Khởi hành</th>
                            <th>Giá</th>
                            <th>Ghế trống</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${flights.map(flight => `
                            <tr>
                                <td>${flight.flightNumber}</td>
                                <td>${flight.airline}</td>
                                <td>${flight.origin} → ${flight.destination}</td>
                                <td>${formatDateTime(flight.departureTime)}</td>
                                <td>${formatPrice(flight.price)}</td>
                                <td>${flight.availableSeats}</td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewFlight('${flight.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editFlight('${flight.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteFlight('${flight.id}')">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Bookings Page
async function renderBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/bookings`).then(r => r.json()).catch(() => []);
        currentData = bookings;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt chỗ</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt chỗ</th>
                            <th>Loại</th>
                            <th>Người đặt</th>
                            <th>Ngày tạo</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.map(booking => `
                            <tr>
                                <td>${booking.id}</td>
                                <td>${booking.type || 'N/A'}</td>
                                <td>${booking.userName || 'N/A'}</td>
                                <td>${formatDate(booking.createdAt)}</td>
                                <td>${formatPrice(booking.totalPrice)}</td>
                                <td><span class="status ${booking.status}">${getStatusText(booking.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-edit" onclick="viewBooking('${booking.id}')">Xem</button>
                                </td>
                            </tr>
                        `).join('') || '<tr><td colspan="7" class="empty-state">Chưa có đặt chỗ nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Users Page
async function renderUsers() {
    const content = document.getElementById('content');
    content.innerHTML = `
        <div class="table-container">
            <div class="table-header">
                <h2>Danh sách Người dùng</h2>
            </div>
            <div class="empty-state">
                <div class="icon">👥</div>
                <p>Chức năng quản lý người dùng sẽ được phát triển sau</p>
            </div>
        </div>
    `;
}

// Modal Functions
function openFlightModal(flightId = null) {
    const flight = flightId ? currentData.find(f => f.id === flightId) : null;
    
    showModal('flight-modal', flight ? 'Sửa Chuyến bay' : 'Thêm Chuyến bay', `
        <form onsubmit="saveFlight(event, '${flightId || ''}')">
            <div class="form-group">
                <label>Hãng hàng không *</label>
                <input type="text" name="airline" value="${flight?.airline || ''}" required>
            </div>
            <div class="form-group">
                <label>Số hiệu *</label>
                <input type="text" name="flightNumber" value="${flight?.flightNumber || ''}" required>
            </div>
            <div class="form-group">
                <label>Điểm đi *</label>
                <input type="text" name="origin" value="${flight?.origin || ''}" required>
            </div>
            <div class="form-group">
                <label>Điểm đến *</label>
                <input type="text" name="destination" value="${flight?.destination || ''}" required>
            </div>
            <div class="form-group">
                <label>Thời gian khởi hành *</label>
                <input type="datetime-local" name="departureTime" value="${flight?.departureTime ? flight.departureTime.slice(0, 16) : ''}" required>
            </div>
            <div class="form-group">
                <label>Thời gian đến *</label>
                <input type="datetime-local" name="arrivalTime" value="${flight?.arrivalTime ? flight.arrivalTime.slice(0, 16) : ''}" required>
            </div>
            <div class="form-group">
                <label>Thời gian bay</label>
                <input type="text" name="duration" value="${flight?.duration || ''}" placeholder="VD: 1h 20m">
            </div>
            <div class="form-group">
                <label>Giá vé *</label>
                <input type="number" name="price" value="${flight?.price || ''}" required>
            </div>
            <div class="form-group">
                <label>Số ghế trống *</label>
                <input type="number" name="availableSeats" value="${flight?.availableSeats || ''}" required>
            </div>
            <div class="form-group">
                <label>Hạng ghế</label>
                <select name="class">
                    <option value="Economy" ${flight?.class === 'Economy' ? 'selected' : ''}>Economy</option>
                    <option value="Business" ${flight?.class === 'Business' ? 'selected' : ''}>Business</option>
                    <option value="First" ${flight?.class === 'First' ? 'selected' : ''}>First</option>
                </select>
            </div>
            <div class="form-group">
                <label>Loại máy bay</label>
                <input type="text" name="aircraftType" value="${flight?.aircraftType || ''}" placeholder="VD: A320">
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secondary" onclick="closeModal()">Hủy</button>
                <button type="submit" class="btn-primary">Lưu</button>
            </div>
        </form>
    `);
}

async function saveFlight(event, flightId) {
    event.preventDefault();
    const formData = new FormData(event.target);
    const data = Object.fromEntries(formData);
    
    try {
        const url = flightId ? `${API_BASE}/flights/${flightId}` : `${API_BASE}/flights`;
        const method = flightId ? 'PUT' : 'POST';
        
        const response = await fetch(url, {
            method,
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(data)
        });
        
        if (response.ok) {
            closeModal();
            renderFlights();
            alert('Lưu thành công!');
        } else {
            alert('Có lỗi xảy ra!');
        }
    } catch (error) {
        alert('Lỗi: ' + error.message);
    }
}

async function deleteFlight(flightId) {
    if (!confirm('Bạn có chắc muốn xóa chuyến bay này?')) return;
    
    try {
        const response = await fetch(`${API_BASE}/flights/${flightId}`, {
            method: 'DELETE'
        });
        
        if (response.ok) {
            renderFlights();
            alert('Xóa thành công!');
        } else {
            alert('Có lỗi xảy ra!');
        }
    } catch (error) {
        alert('Lỗi: ' + error.message);
    }
}

function editFlight(flightId) {
    openFlightModal(flightId);
}

// Extract location from tour title
function extractLocation(title) {
    // Remove "Tour" prefix
    let location = title.replace(/^Tour\s+/i, '');
    
    // Extract main location (before - or other separators)
    const match = location.match(/^([^-–—]+)/);
    if (match) {
        location = match[1].trim();
    }
    
    return location || 'N/A';
}

// Calculate duration from itinerary
function calculateDuration(itinerary) {
    if (!itinerary) return 'N/A';
    
    const days = Object.keys(itinerary).filter(k => k.startsWith('day')).length;
    if (days === 0) return 'N/A';
    if (days === 1) return '1 ngày';
    
    const nights = days - 1;
    return `${days}N${nights}Đ`;
}

// Helper Functions
function showModal(id, title, body) {
    const existingModal = document.querySelector('.modal');
    if (existingModal) existingModal.remove();
    
    const modal = document.createElement('div');
    modal.className = 'modal show';
    modal.innerHTML = `
        <div class="modal-content">
            <div class="modal-header">
                <h2>${title}</h2>
                <button class="btn-close" onclick="closeModal()">×</button>
            </div>
            <div class="modal-body">
                ${body}
            </div>
        </div>
    `;
    document.body.appendChild(modal);
    
    modal.addEventListener('click', (e) => {
        if (e.target === modal) closeModal();
    });
}

function closeModal() {
    const modal = document.querySelector('.modal');
    if (modal) modal.remove();
}

function formatPrice(price) {
    if (!price) return 'N/A';
    return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(price);
}

function formatCurrency(price) {
    if (!price) return 'N/A';
    return new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND' }).format(price);
}

function formatDate(dateStr) {
    if (!dateStr) return 'N/A';
    return new Date(dateStr).toLocaleDateString('vi-VN');
}

function formatDateTime(dateStr) {
    if (!dateStr) return 'N/A';
    return new Date(dateStr).toLocaleString('vi-VN', { 
        day: '2-digit', 
        month: '2-digit', 
        year: 'numeric',
        hour: '2-digit', 
        minute: '2-digit' 
    });
}

function getStatusText(status) {
    const statusMap = {
        'active': 'Hoạt động',
        'pending': 'Chờ xử lý',
        'cancelled': 'Đã hủy',
        'completed': 'Hoàn thành'
    };
    return statusMap[status] || status;
}

// Tour Functions
function viewTour(tourId) {
    const tour = currentData.find(t => t.id === tourId);
    if (!tour) return;
    const itineraryObj = typeof tour.itinerary === 'string' ? (JSON.parse(tour.itinerary || '{}')) : (tour.itinerary || {});
    const itineraryHTML = renderItineraryHTML(itineraryObj);
    showModal('tour-detail', 'Chi tiết Tour', `
        <div class="detail-content">
            <img src="${tour.image}" style="width:100%; border-radius:8px; margin-bottom:16px;">
            <h3 style="margin-top:0;">${tour.title}</h3>
            <p><strong>Địa điểm:</strong> ${tour.destination || 'N/A'}</p>
            <p><strong>Thời gian:</strong> ${tour.duration || calculateDuration(itineraryObj)}</p>
            <p><strong>Giá:</strong> ${formatPrice(tour.price)}</p>
            <p><strong>Đánh giá:</strong> ⭐ ${tour.rating || 'N/A'} (${tour.reviewCount || 0} đánh giá)</p>
            <p><strong>Mô tả:</strong> ${tour.description || 'Chưa có mô tả'}</p>
            ${itineraryHTML}
        </div>
        <div class="modal-footer" style="margin-top:16px;">
            <button class="btn-secondary" onclick="closeModal()">Đóng</button>
        </div>
    `);
}

function addItineraryDay() {
    const container = document.getElementById('itineraryContainer');
    const dayCount = container.querySelectorAll('.itinerary-day').length + 1;
    const dayDiv = document.createElement('div');
    dayDiv.className = 'itinerary-day';
    dayDiv.dataset.day = dayCount;
    dayDiv.innerHTML = `
        <div style="display:flex; justify-content:space-between; align-items:center;">
            <label style="font-weight:600;">Ngày ${dayCount}</label>
            <div>
                <button type="button" class="btn-secondary" style="padding:4px 8px; font-size:12px;" onclick="addActivityRow(this.closest('.itinerary-day'))">+ Thêm địa điểm</button>
                <button type="button" class="btn-delete" style="padding:4px 8px; font-size:12px;" onclick="this.closest('.itinerary-day').remove()">Xóa ngày</button>
            </div>
        </div>
        <div class="activities-container"></div>
    `;
    container.appendChild(dayDiv);
    // Add first activity row by default
    addActivityRow(dayDiv);
}

function addActivityRow(dayDiv) {
    const day = dayDiv.dataset.day;
    const activitiesContainer = dayDiv.querySelector('.activities-container');
    const idx = activitiesContainer.querySelectorAll('.activity-row').length + 1;
    const row = document.createElement('div');
    row.className = 'activity-row';
    row.style.cssText = 'border:1px solid #ddd; padding:8px; border-radius:6px; margin-top:8px; background:#fafafa;';
    row.innerHTML = `
        <div style="display:flex; gap:8px; flex-wrap:wrap;">
            <input type="text" name="activity_title" placeholder="Tiêu đề hoạt động" style="flex:1; min-width:160px;">
            <input type="text" name="activity_time" placeholder="Thời gian (VD: 08:00)" style="width:140px;">
            <input type="text" name="activity_image" placeholder="URL hình ảnh" style="flex:1; min-width:180px;">
            <button type="button" class="btn-delete" style="padding:4px 8px; font-size:12px;" onclick="this.closest('.activity-row').remove()">Xóa</button>
        </div>
    `;
    activitiesContainer.appendChild(row);
}

function openTourModal() {
    let selectedFiles = [];
    
    showModal('tour-add', 'Thêm Tour Mới', `
        <form id="tourForm" class="modal-form">
            <div class="form-group">
                <label>Tên Tour *</label>
                <input type="text" name="name" required>
            </div>
            
            <div class="form-group">
                <label>Mô tả</label>
                <textarea name="description" rows="4"></textarea>
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label>Địa điểm *</label>
                    <input type="text" name="destination" required>
                </div>
                
                <div class="form-group">
                    <label>Thời gian *</label>
                    <input type="text" name="duration" placeholder="VD: 3N2Đ" required>
                </div>
            </div>
            
            <div class="form-row">
                <div class="form-group">
                    <label>Giá (VNĐ) *</label>
                    <input type="number" name="price" required>
                </div>
                
                <div class="form-group">
                    <label>Danh mục</label>
                    <input type="text" name="categoryId" placeholder="VD: cat_day_tour">
                </div>
            </div>
            
            <div class="form-group">
                <label>Lịch trình</label>
                <div id="itineraryContainer">
                    <!-- Days will be appended here -->
                </div>
                <button type="button" class="btn-secondary" onclick="addItineraryDay()" style="margin-top: 8px;">+ Thêm ngày</button>
            </div>
            
            <div class="form-group">
                <label>Hình ảnh *</label>
                <input type="file" id="tourImageInput" accept="image/*" multiple style="margin-bottom: 10px;">
                <div id="imagePreviewContainer" style="display: flex; gap: 10px; flex-wrap: wrap; margin-top: 10px;"></div>
                <small>Chọn nhiều ảnh. Ảnh đầu tiên sẽ là ảnh đại diện.</small>
            </div>
            
            <div class="form-actions">
                <button type="button" class="btn-secondary" onclick="closeModal()">Hủy</button>
                <button type="submit" class="btn-primary">Thêm Tour</button>
            </div>
        </form>
    `);
    
    // Handle image selection
    document.getElementById('tourImageInput').addEventListener('change', (e) => {
        selectedFiles = Array.from(e.target.files);
        const container = document.getElementById('imagePreviewContainer');
        container.innerHTML = '';
        
        selectedFiles.forEach((file, index) => {
            createImagePreview(file).then(dataUrl => {
                const div = document.createElement('div');
                div.style.position = 'relative';
                div.innerHTML = `
                    <img src="${dataUrl}" style="width: 100px; height: 100px; object-fit: cover; border-radius: 4px;">
                    ${index === 0 ? '<small style="position: absolute; top: 0; left: 0; background: #1976D2; color: white; padding: 2px 6px; font-size: 10px;">Đại diện</small>' : ''}
                `;
                container.appendChild(div);
            });
        });
    });
    
    // Handle form submit
    document.getElementById('tourForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        
        if (selectedFiles.length === 0) {
            alert('Vui lòng chọn ít nhất 1 ảnh');
            return;
        }
        
        const submitBtn = e.target.querySelector('button[type="submit"]');
        submitBtn.disabled = true;
        submitBtn.textContent = 'Đang tải ảnh...';
        
        try {
            // Upload main tour images
            const uploadPromises = selectedFiles.map(file => uploadImage(file, 'tours'));
            const uploadResults = await Promise.all(uploadPromises);
            
            submitBtn.textContent = 'Đang tải ảnh lịch trình...';
            
            // Prepare tour data
            const formData = new FormData(e.target);
            
            // Build itinerary object: multiple activities per day
            const itinerary = {};
            const dayDivs = document.querySelectorAll('#itineraryContainer .itinerary-day');
            dayDivs.forEach((dayDiv, index) => {
                const dayKey = `day${index + 1}`; // sequential numbering
                const activities = [];
                dayDiv.querySelectorAll('.activity-row').forEach(row => {
                    const title = row.querySelector('input[name="activity_title"]').value.trim();
                    const time = row.querySelector('input[name="activity_time"]').value.trim();
                    const imageUrl = row.querySelector('input[name="activity_image"]').value.trim();
                    if (title) {
                        activities.push({
                            title,
                            time: time || 'Cả ngày',
                            image: imageUrl || null
                        });
                    }
                });
                if (activities.length > 0) {
                    itinerary[dayKey] = activities;
                }
            });
            
            submitBtn.textContent = 'Đang lưu...';
            
            const tourData = {
                name: formData.get('name'),
                description: formData.get('description'),
                destination: formData.get('destination'),
                duration: formData.get('duration'),
                price: parseFloat(formData.get('price')),
                categoryId: formData.get('categoryId') || 'cat_day_tour',
                imageUrl: uploadResults[0].path, // First image as main
                images: uploadResults.map(r => r.path), // All images
                itinerary: itinerary,
                rating: 4.5,
                reviewCount: 0
            };
            
            // Save to database
            const saveResponse = await fetch(`${API_BASE}/tours`, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/json'
                },
                body: JSON.stringify(tourData)
            });
            
            if (!saveResponse.ok) {
                const error = await saveResponse.json();
                throw new Error(error.error || 'Lưu tour thất bại');
            }
            
            const result = await saveResponse.json();
            console.log('Tour saved:', result);
            
            alert('Thêm tour thành công!');
            closeModal();
            renderTours(); // Reload tour list
            
        } catch (error) {
            console.error('Error:', error);
            alert('Lỗi: ' + error.message);
            submitBtn.disabled = false;
            submitBtn.textContent = 'Thêm Tour';
        }
    });

    // Initialize first day automatically
    addItineraryDay();
}
// ---------- Itinerary Helpers (detail & edit) ----------
function renderItineraryHTML(itinerary) {
    const dayKeys = Object.keys(itinerary || {}).filter(k => k.startsWith('day'));
    if (dayKeys.length === 0) return '<p><strong>Lịch trình:</strong> Chưa có</p>';
    let html = `<div style="margin-top:12px;"><strong>Lịch trình (${dayKeys.length} ngày):</strong>`;
    dayKeys.sort((a,b) => parseInt(a.replace('day','')) - parseInt(b.replace('day','')));
    dayKeys.forEach(dayKey => {
        html += `<div style=\"margin-top:8px; padding:8px; border:1px solid #e0e0e0; border-radius:6px; background:#f9f9f9;\">`;
        html += `<div style=\"font-weight:600; margin-bottom:4px;\">${dayKey.replace('day','Ngày ')}</div>`;
        const activities = itinerary[dayKey] || [];
        activities.forEach(act => {
            html += `<div style=\"display:flex; gap:8px; align-items:center; margin:4px 0;\">`;
            html += `<div style=\"width:70px; font-size:12px; color:#555;\">${act.time || ''}</div>`;
            html += `<div style=\"flex:1;\">${act.title}</div>`;
            if (act.image) {
                html += `<a href=\"${act.image}\" target=\"_blank\" style=\"font-size:11px; color:#1976D2;\">Ảnh</a>`;
            }
            html += `</div>`;
        });
        html += `</div>`;
    });
    html += `</div>`;
    return html;
}

function toRelativePath(url) {
    if (!url) return '';
    return url.replace('http://localhost:4000/uploads/', '');
}

function editTour(tourId) { 
    const tour = currentData.find(t => t.id === tourId);
    if (!tour) return;
    const itineraryObj = typeof tour.itinerary === 'string' ? (JSON.parse(tour.itinerary || '{}')) : (tour.itinerary || {});
    let selectedFiles = [];
    showModal('tour-edit', 'Sửa Tour', `
        <form id=\"tourEditForm\" class=\"modal-form\">
            <div class=\"form-group\">
                <label>Tên Tour *</label>
                <input type=\"text\" name=\"name\" value=\"${tour.title}\" required>
            </div>
            <div class=\"form-group\">
                <label>Mô tả</label>
                <textarea name=\"description\" rows=\"3\">${tour.description || ''}</textarea>
            </div>
            <div class=\"form-row\">
                <div class=\"form-group\">
                    <label>Địa điểm *</label>
                    <input type=\"text\" name=\"destination\" value=\"${tour.destination || ''}\" required>
                </div>
                <div class=\"form-group\">
                    <label>Thời gian *</label>
                    <input type=\"text\" name=\"duration\" value=\"${tour.duration || calculateDuration(itineraryObj)}\" required>
                </div>
            </div>
            <div class=\"form-row\">
                <div class=\"form-group\">
                    <label>Giá (VNĐ) *</label>
                    <input type=\"number\" name=\"price\" value=\"${tour.price}\" required>
                </div>
                <div class=\"form-group\">
                    <label>Danh mục</label>
                    <input type=\"text\" name=\"categoryId\" value=\"${tour.category || 'cat_day_tour'}\">
                </div>
            </div>
            <div class=\"form-group\">
                <label>Thay ảnh (tùy chọn)</label>
                <input type=\"file\" id=\"tourEditImageInput\" accept=\"image/*\" multiple style=\"margin-bottom:10px;\">
                <div id=\"editImagePreviewContainer\" style=\"display:flex; gap:10px; flex-wrap:wrap; margin-top:10px;\"></div>
                <small>Nếu không chọn ảnh mới sẽ giữ ảnh cũ.</small>
            </div>
            <div class=\"form-group\">
                <label>Lịch trình</label>
                <div id=\"editItineraryContainer\"></div>
                <button type=\"button\" class=\"btn-secondary\" onclick=\"addItineraryDayEdit()\" style=\"margin-top:8px;\">+ Thêm ngày</button>
            </div>
            <div class=\"form-actions\">
                <button type=\"button\" class=\"btn-secondary\" onclick=\"closeModal()\">Hủy</button>
                <button type=\"submit\" class=\"btn-primary\">Lưu</button>
            </div>
        </form>
    `);
    document.getElementById('tourEditImageInput').addEventListener('change', (e) => {
        selectedFiles = Array.from(e.target.files);
        const container = document.getElementById('editImagePreviewContainer');
        container.innerHTML = '';
        selectedFiles.forEach((file, index) => {
            createImagePreview(file).then(dataUrl => {
                const div = document.createElement('div');
                div.style.position = 'relative';
                div.innerHTML = `<img src=\"${dataUrl}\" style=\"width:100px; height:100px; object-fit:cover; border-radius:4px;\">${index===0?'<small style=\"position:absolute; top:0; left:0; background:#1976D2; color:#fff; padding:2px 6px; font-size:10px;\">Đại diện</small>':''}`;
                container.appendChild(div);
            });
        });
    });
    populateEditItinerary(itineraryObj);
    document.getElementById('tourEditForm').addEventListener('submit', async (e) => {
        e.preventDefault();
        const btn = e.target.querySelector('button[type="submit"]');
        btn.disabled = true; btn.textContent = 'Đang lưu...';
        try {
            let newGallery = null;
            if (selectedFiles.length) {
                btn.textContent = 'Đang upload ảnh...';
                const uploaded = await Promise.all(selectedFiles.map(f => uploadImage(f, 'tours')));
                newGallery = uploaded.map(r => r.path);
            }
            // Rebuild itinerary
            const itinerary = {};
            document.querySelectorAll('#editItineraryContainer .itinerary-day').forEach((dayDiv, idx) => {
                const dayKey = `day${idx+1}`; const acts=[];
                dayDiv.querySelectorAll('.activity-row').forEach(row => {
                    const title = row.querySelector('input[name="activity_title"]').value.trim();
                    const time = row.querySelector('input[name="activity_time"]').value.trim();
                    const img = row.querySelector('input[name="activity_image"]').value.trim();
                    if (title) acts.push({ title, time: time||'Cả ngày', image: img||null });
                });
                if (acts.length) itinerary[dayKey]=acts;
            });
            const formData = new FormData(e.target);
            const payload = {
                name: formData.get('name'),
                description: formData.get('description'),
                destination: formData.get('destination'),
                duration: formData.get('duration'),
                price: parseFloat(formData.get('price')),
                categoryId: formData.get('categoryId') || 'cat_day_tour',
                imageUrl: newGallery ? newGallery[0] : toRelativePath(tour.image),
                images: newGallery ? newGallery : tour.images.map(toRelativePath),
                itinerary,
                rating: tour.rating,
                reviewCount: tour.reviewCount
            };
            const resp = await fetch(`${API_BASE}/tours/${tour.id}`, { method:'PUT', headers:{'Content-Type':'application/json'}, body: JSON.stringify(payload) });
            if (!resp.ok) throw new Error('Cập nhật thất bại');
            alert('Cập nhật thành công');
            closeModal();
            renderTours();
        } catch(err){
            console.error(err); alert('Lỗi: '+err.message); btn.disabled=false; btn.textContent='Lưu';
        }
    });
}

function populateEditItinerary(itinerary) {
    const container = document.getElementById('editItineraryContainer');
    container.innerHTML='';
    const dayKeys = Object.keys(itinerary||{}).filter(k=>k.startsWith('day'));
    if (!dayKeys.length) { addItineraryDayEdit(); return; }
    dayKeys.sort((a,b)=>parseInt(a.replace('day',''))-parseInt(b.replace('day','')));
    dayKeys.forEach((dayKey,i)=>{
        const dayDiv = createEditDay(i+1); container.appendChild(dayDiv);
        (itinerary[dayKey]||[]).forEach(act=> addActivityRowEdit(dayDiv, act));
    });
}

function createEditDay(dayNumber){
    const dayDiv=document.createElement('div'); dayDiv.className='itinerary-day'; dayDiv.dataset.day=dayNumber;
    dayDiv.innerHTML=`<div style=\"display:flex; justify-content:space-between; align-items:center; margin-top:8px;\"><label style=\"font-weight:600;\">Ngày ${dayNumber}</label><div><button type=\"button\" class=\"btn-secondary\" style=\"padding:4px 8px; font-size:12px;\" onclick=\"addActivityRowEdit(this.closest('.itinerary-day'))\">+ Thêm địa điểm</button><button type=\"button\" class=\"btn-delete\" style=\"padding:4px 8px; font-size:12px;\" onclick=\"this.closest('.itinerary-day').remove()\">Xóa ngày</button></div></div><div class=\"activities-container\"></div>`;
    return dayDiv;
}

function addItineraryDayEdit(){
    const container=document.getElementById('editItineraryContainer');
    const dayCount=container.querySelectorAll('.itinerary-day').length+1;
    const d=createEditDay(dayCount); container.appendChild(d); addActivityRowEdit(d);
}

function addActivityRowEdit(dayDiv, activity={}){
    const cont=dayDiv.querySelector('.activities-container');
    const row=document.createElement('div'); row.className='activity-row'; row.style.cssText='border:1px solid #ddd; padding:8px; border-radius:6px; margin-top:8px; background:#fafafa;';
    row.innerHTML=`<div style=\"display:flex; gap:8px; flex-wrap:wrap;\"><input type=\"text\" name=\"activity_title\" placeholder=\"Tiêu đề\" value=\"${activity.title||''}\" style=\"flex:1; min-width:160px;\"><input type=\"text\" name=\"activity_time\" placeholder=\"Thời gian\" value=\"${activity.time||''}\" style=\"width:140px;\"><input type=\"text\" name=\"activity_image\" placeholder=\"URL hình ảnh\" value=\"${activity.image||''}\" style=\"flex:1; min-width:180px;\"><button type=\"button\" class=\"btn-delete\" style=\"padding:4px 8px; font-size:12px;\" onclick=\"this.closest('.activity-row').remove()\">Xóa</button></div>`;
    cont.appendChild(row);
}

// Toggle remove state for existing gallery image
function toggleRemoveImage(btn){
    const wrapper = btn.closest('.gallery-image');
    if (!wrapper) return;
    wrapper.classList.toggle('removed');
    if (wrapper.classList.contains('removed')) {
        btn.textContent='Hoàn tác';
        wrapper.style.opacity='0.4';
    } else {
        btn.textContent='Xóa';
        wrapper.style.opacity='1';
    }
}
// (Removed duplicate old editTour)

async function deleteTour(id) {
    if (!confirm('Bạn có chắc muốn xóa tour này?')) return;
    
    try {
        const response = await fetch(`${API_BASE}/tours/${id}`, {
            method: 'DELETE'
        });
        
        if (!response.ok) {
            const error = await response.json();
            throw new Error(error.error || 'Xóa tour thất bại');
        }
        
        alert('Xóa tour thành công!');
        renderTours(); // Reload tour list
        
    } catch (error) {
        console.error('Error deleting tour:', error);
        alert('Lỗi: ' + error.message);
    }
}

// Tours Page
async function renderTours() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const tours = await fetch(`${API_BASE}/tours`).then(r => r.json());
        currentData = tours;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Tours</h2>
                    <button class="btn-primary" onclick="openTourModal()">
                        <span>+</span>
                        Thêm Tour
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Tên Tour</th>
                            <th>Địa điểm</th>
                            <th>Thời gian</th>
                            <th>Giá</th>
                            <th>Đánh giá</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${tours.map(tour => `
                            <tr>
                                <td>${tour.title}</td>
                                <td>${tour.destination || 'N/A'}</td>
                                <td>${tour.duration || 'N/A'}</td>
                                <td>${formatCurrency(tour.price)}</td>
                                <td>${tour.rating || 0} ⭐ (${tour.reviewCount || 0})</td>
                                <td>
                                    <button class="btn-view" onclick="viewTour(${tour.id})">Chi tiết</button>
                                    <button class="btn-edit" onclick="editTour(${tour.id})">Sửa</button>
                                    <button class="btn-delete" onclick="deleteTour(${tour.id})">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
        
    } catch (error) {
        console.error('Error loading tours:', error);
        content.innerHTML = `<div class="error">Lỗi tải dữ liệu: ${error.message}</div>`;
    }
}

// Hotels Page
async function renderHotels() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const lodgings = await fetch(`${API_BASE}/lodgings?type=hotel`).then(r => r.json());
        currentData = lodgings;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Khách sạn</h2>
                    <button class="btn-primary" onclick="openHotelModal()">
                        <span>+</span>
                        Thêm Khách sạn
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Tên</th>
                            <th>Địa điểm</th>
                            <th>Loại</th>
                            <th>Giá/đêm</th>
                            <th>Đánh giá</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${lodgings.map(hotel => `
                            <tr>
                                <td>${hotel.title}</td>
                                <td>${hotel.location}</td>
                                <td>${hotel.type || 'Hotel'}</td>
                                <td>${formatPrice(hotel.pricePerNight)}</td>
                                <td>⭐ ${hotel.rating || 'N/A'}</td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewHotel('${hotel.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editHotel('${hotel.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteHotel('${hotel.id}')">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Homestays Page
async function renderHomestays() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const lodgings = await fetch(`${API_BASE}/lodgings?type=homestay`).then(r => r.json());
        currentData = lodgings;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Homestay</h2>
                    <button class="btn-primary" onclick="openHomestayModal()">
                        <span>+</span>
                        Thêm Homestay
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Tên</th>
                            <th>Địa điểm</th>
                            <th>Loại</th>
                            <th>Giá/đêm</th>
                            <th>Đánh giá</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${lodgings.map(homestay => `
                            <tr>
                                <td>${homestay.title}</td>
                                <td>${homestay.location}</td>
                                <td>${homestay.type || 'Homestay'}</td>
                                <td>${formatPrice(homestay.pricePerNight)}</td>
                                <td>⭐ ${homestay.rating || 'N/A'}</td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewHomestay('${homestay.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editHomestay('${homestay.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteHomestay('${homestay.id}')">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Motels Page
async function renderMotels() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const lodgings = await fetch(`${API_BASE}/lodgings?type=motel`).then(r => r.json());
        currentData = lodgings;
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Motel</h2>
                    <button class="btn-primary" onclick="openMotelModal()">
                        <span>+</span>
                        Thêm Motel
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Tên</th>
                            <th>Địa điểm</th>
                            <th>Loại</th>
                            <th>Giá/đêm</th>
                            <th>Đánh giá</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${lodgings.map(motel => `
                            <tr>
                                <td>${motel.title}</td>
                                <td>${motel.location}</td>
                                <td>${motel.type || 'Motel'}</td>
                                <td>${formatPrice(motel.pricePerNight)}</td>
                                <td>⭐ ${motel.rating || 'N/A'}</td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewMotel('${motel.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editMotel('${motel.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteMotel('${motel.id}')">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

// Lodging Functions
function viewLodging(lodgingId) {
    const lodging = currentData.find(l => l.id === lodgingId);
    if (!lodging) return;
    
    showModal('lodging-detail', 'Chi tiết Khách sạn', `
        <div class="detail-content">
            <img src="${lodging.image}" style="width:100%; border-radius:8px; margin-bottom:16px;">
            <h3>${lodging.title}</h3>
            <p><strong>Địa điểm:</strong> ${lodging.location || 'N/A'}</p>
            <p><strong>Loại:</strong> ${lodging.type || 'N/A'}</p>
            <p><strong>Giá/đêm:</strong> ${formatPrice(lodging.pricePerNight)}</p>
            <p><strong>Đánh giá:</strong> ⭐ ${lodging.rating || 'N/A'}</p>
            <p><strong>Mô tả:</strong> ${lodging.description || 'Chưa có mô tả'}</p>
        </div>
        <div class="modal-footer">
            <button class="btn-secondary" onclick="closeModal()">Đóng</button>
        </div>
    `);
}

function openLodgingModal() { alert('Chức năng thêm khách sạn đang phát triển'); }
function editLodging() { alert('Chức năng sửa khách sạn đang phát triển'); }
function deleteLodging(id) {
    if (confirm('Bạn có chắc muốn xóa khách sạn này?')) {
        alert('Chức năng xóa khách sạn đang phát triển');
    }
}

// Motel Functions
function viewMotel(motelId) {
    const motel = currentData.find(m => m.id === motelId);
    if (!motel) return;
    
    showModal('motel-detail', 'Chi tiết Motel', `
        <div class="detail-content">
            <h3>${motel.title}</h3>
            ${motel.imageUrl ? `<img src="${motel.imageUrl}" alt="${motel.title}" style="max-width: 100%; border-radius: 8px; margin: 16px 0;">` : ''}
            <div class="detail-grid">
                <div class="detail-item">
                    <span class="label">Địa điểm:</span>
                    <span class="value">${motel.location}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Loại:</span>
                    <span class="value">${motel.type || 'Motel'}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Giá mỗi đêm:</span>
                    <span class="value">${formatPrice(motel.pricePerNight)}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Đánh giá:</span>
                    <span class="value">⭐ ${motel.rating || 'N/A'} (${motel.reviewCount || 0} đánh giá)</span>
                </div>
                ${motel.amenities ? `
                <div class="detail-item full-width">
                    <span class="label">Tiện nghi:</span>
                    <span class="value">${motel.amenities.join(', ')}</span>
                </div>
                ` : ''}
                ${motel.description ? `
                <div class="detail-item full-width">
                    <span class="label">Mô tả:</span>
                    <span class="value">${motel.description}</span>
                </div>
                ` : ''}
            </div>
        </div>
    `);
}

// Hotel Functions
function viewHotel(hotelId) {
    const hotel = currentData.find(h => h.id === hotelId);
    if (!hotel) return;
    
    showModal('hotel-detail', 'Chi tiết Khách sạn', `
        <div class="detail-content">
            <h3>${hotel.title}</h3>
            ${hotel.imageUrl ? `<img src="${hotel.imageUrl}" alt="${hotel.title}" style="max-width: 100%; border-radius: 8px; margin: 16px 0;">` : ''}
            <div class="detail-grid">
                <div class="detail-item">
                    <span class="label">Địa điểm:</span>
                    <span class="value">${hotel.location}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Loại:</span>
                    <span class="value">${hotel.type || 'Hotel'}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Giá mỗi đêm:</span>
                    <span class="value">${formatPrice(hotel.pricePerNight)}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Đánh giá:</span>
                    <span class="value">⭐ ${hotel.rating || 'N/A'} (${hotel.reviewCount || 0} đánh giá)</span>
                </div>
                ${hotel.amenities ? `
                <div class="detail-item full-width">
                    <span class="label">Tiện nghi:</span>
                    <span class="value">${hotel.amenities.join(', ')}</span>
                </div>
                ` : ''}
                ${hotel.description ? `
                <div class="detail-item full-width">
                    <span class="label">Mô tả:</span>
                    <span class="value">${hotel.description}</span>
                </div>
                ` : ''}
            </div>
        </div>
    `);
}

function openHotelModal() { alert('Chức năng thêm khách sạn đang phát triển'); }
function editHotel() { alert('Chức năng sửa khách sạn đang phát triển'); }
function deleteHotel(id) {
    if (confirm('Bạn có chắc muốn xóa khách sạn này?')) {
        alert('Chức năng xóa khách sạn đang phát triển');
    }
}

// Homestay Functions
function viewHomestay(homestayId) {
    const homestay = currentData.find(h => h.id === homestayId);
    if (!homestay) return;
    
    showModal('homestay-detail', 'Chi tiết Homestay', `
        <div class="detail-content">
            <h3>${homestay.title}</h3>
            ${homestay.imageUrl ? `<img src="${homestay.imageUrl}" alt="${homestay.title}" style="max-width: 100%; border-radius: 8px; margin: 16px 0;">` : ''}
            <div class="detail-grid">
                <div class="detail-item">
                    <span class="label">Địa điểm:</span>
                    <span class="value">${homestay.location}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Loại:</span>
                    <span class="value">${homestay.type || 'Homestay'}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Giá mỗi đêm:</span>
                    <span class="value">${formatPrice(homestay.pricePerNight)}</span>
                </div>
                <div class="detail-item">
                    <span class="label">Đánh giá:</span>
                    <span class="value">⭐ ${homestay.rating || 'N/A'} (${homestay.reviewCount || 0} đánh giá)</span>
                </div>
                ${homestay.amenities ? `
                <div class="detail-item full-width">
                    <span class="label">Tiện nghi:</span>
                    <span class="value">${homestay.amenities.join(', ')}</span>
                </div>
                ` : ''}
                ${homestay.description ? `
                <div class="detail-item full-width">
                    <span class="label">Mô tả:</span>
                    <span class="value">${homestay.description}</span>
                </div>
                ` : ''}
            </div>
        </div>
    `);
}

function openHomestayModal() { alert('Chức năng thêm homestay đang phát triển'); }
function editHomestay() { alert('Chức năng sửa homestay đang phát triển'); }
function deleteHomestay(id) {
    if (confirm('Bạn có chắc muốn xóa homestay này?')) {
        alert('Chức năng xóa homestay đang phát triển');
    }
}

function openMotelModal() { alert('Chức năng thêm motel đang phát triển'); }
function editMotel() { alert('Chức năng sửa motel đang phát triển'); }
function deleteMotel(id) {
    if (confirm('Bạn có chắc muốn xóa motel này?')) {
        alert('Chức năng xóa motel đang phát triển');
    }
}

// Flight Functions  
function viewFlight(flightId) {
    const flight = currentData.find(f => f.id === flightId);
    if (!flight) return;
    
    showModal('flight-detail', 'Chi tiết Chuyến bay', `
        <div class="detail-content">
            <h3>${flight.airline} - ${flight.flightNumber}</h3>
            <p><strong>Tuyến bay:</strong> ${flight.origin} → ${flight.destination}</p>
            <p><strong>Khởi hành:</strong> ${formatDateTime(flight.departureTime)}</p>
            <p><strong>Hạ cánh:</strong> ${formatDateTime(flight.arrivalTime)}</p>
            <p><strong>Thời gian bay:</strong> ${flight.duration || 'N/A'}</p>
            <p><strong>Giá vé:</strong> ${formatPrice(flight.price)}</p>
            <p><strong>Ghế trống:</strong> ${flight.availableSeats}</p>
            <p><strong>Hạng ghế:</strong> ${flight.class || 'Economy'}</p>
            <p><strong>Loại máy bay:</strong> ${flight.aircraftType || 'N/A'}</p>
        </div>
        <div class="modal-footer">
            <button class="btn-secondary" onclick="closeModal()">Đóng</button>
        </div>
    `);
}

// Booking Pages
async function renderTourBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/tour-bookings`).then(r => r.json()).catch(() => []);
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Tour</h2>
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
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.tourName || 'N/A'}</td>
                                <td>${b.customerName || 'N/A'}</td>
                                <td>${formatDate(b.bookingDate)}</td>
                                <td>${b.numberOfPeople || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'tour')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="8" class="empty-state">Chưa có đặt tour nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderHotelBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/lodging-bookings?type=hotel`).then(r => r.json()).catch(() => []);
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Khách sạn</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Khách sạn</th>
                            <th>Khách hàng</th>
                            <th>Check-in</th>
                            <th>Check-out</th>
                            <th>Số đêm</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.lodgingName || 'N/A'}</td>
                                <td>${b.customerName || 'N/A'}</td>
                                <td>${formatDate(b.checkIn)}</td>
                                <td>${formatDate(b.checkOut)}</td>
                                <td>${b.nights || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'hotel')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="9" class="empty-state">Chưa có đặt khách sạn nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderHomestayBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/lodging-bookings?type=homestay`).then(r => r.json()).catch(() => []);
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Homestay</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Homestay</th>
                            <th>Khách hàng</th>
                            <th>Check-in</th>
                            <th>Check-out</th>
                            <th>Số đêm</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.lodgingName || 'N/A'}</td>
                                <td>${b.customerName || 'N/A'}</td>
                                <td>${formatDate(b.checkIn)}</td>
                                <td>${formatDate(b.checkOut)}</td>
                                <td>${b.nights || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'homestay')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="9" class="empty-state">Chưa có đặt homestay nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderMotelBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/lodging-bookings?type=motel`).then(r => r.json()).catch(() => []);
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Nhà nghỉ</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Nhà nghỉ</th>
                            <th>Khách hàng</th>
                            <th>Check-in</th>
                            <th>Check-out</th>
                            <th>Số đêm</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.lodgingName || 'N/A'}</td>
                                <td>${b.customerName || 'N/A'}</td>
                                <td>${formatDate(b.checkIn)}</td>
                                <td>${formatDate(b.checkOut)}</td>
                                <td>${b.nights || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'motel')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="9" class="empty-state">Chưa có đặt nhà nghỉ nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderLodgingBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/lodging-bookings`).then(r => r.json()).catch(() => []);
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Khách sạn</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Khách sạn</th>
                            <th>Khách hàng</th>
                            <th>Check-in</th>
                            <th>Check-out</th>
                            <th>Số đêm</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.lodgingName || 'N/A'}</td>
                                <td>${b.customerName || 'N/A'}</td>
                                <td>${formatDate(b.checkIn)}</td>
                                <td>${formatDate(b.checkOut)}</td>
                                <td>${b.nights || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'lodging')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="9" class="empty-state">Chưa có đặt khách sạn nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderFlightBookings() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const bookings = await fetch(`${API_BASE}/bookings`).then(r => r.json()).catch(() => [])
            .then(all => all.filter(b => b.type === 'flight'));
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Đặt Chuyến bay</h2>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Mã đặt</th>
                            <th>Chuyến bay</th>
                            <th>Khách hàng</th>
                            <th>Ngày bay</th>
                            <th>Số hành khách</th>
                            <th>Tổng tiền</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${bookings.length > 0 ? bookings.map(b => `
                            <tr>
                                <td>${b.id}</td>
                                <td>${b.flightNumber || 'N/A'}</td>
                                <td>${b.userName || 'N/A'}</td>
                                <td>${formatDate(b.flightDate)}</td>
                                <td>${b.passengers || 1}</td>
                                <td>${formatPrice(b.totalPrice)}</td>
                                <td><span class="status ${b.status}">${getStatusText(b.status)}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewBookingDetail('${b.id}', 'flight')">Xem</button>
                                </td>
                            </tr>
                        `).join('') : '<tr><td colspan="8" class="empty-state">Chưa có đặt chuyến bay nào</td></tr>'}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

async function renderDeals() {
    const content = document.getElementById('content');
    content.innerHTML = '<div class="loading">Đang tải...</div>';
    
    try {
        const deals = await fetch(`${API_BASE}/deals`).then(r => r.json());
        
        content.innerHTML = `
            <div class="table-container">
                <div class="table-header">
                    <h2>Danh sách Ưu đãi</h2>
                    <button class="btn-primary" onclick="openDealModal()">
                        <span>+</span>
                        Thêm Ưu đãi
                    </button>
                </div>
                <table>
                    <thead>
                        <tr>
                            <th>Tiêu đề</th>
                            <th>Loại</th>
                            <th>Giảm giá</th>
                            <th>Ngày bắt đầu</th>
                            <th>Ngày kết thúc</th>
                            <th>Trạng thái</th>
                            <th>Thao tác</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${deals.map(deal => `
                            <tr>
                                <td>${deal.title}</td>
                                <td>${deal.type || 'N/A'}</td>
                                <td>${deal.discount}%</td>
                                <td>${formatDate(deal.startDate)}</td>
                                <td>${formatDate(deal.endDate)}</td>
                                <td><span class="status ${deal.isActive ? 'active' : 'cancelled'}">${deal.isActive ? 'Hoạt động' : 'Hết hạn'}</span></td>
                                <td class="actions">
                                    <button class="btn-view" onclick="viewDeal('${deal.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editDeal('${deal.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteDeal('${deal.id}')">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        content.innerHTML = `<div class="empty-state">Lỗi: ${error.message}</div>`;
    }
}

function viewBookingDetail(id, type) {
    alert(`Xem chi tiết đặt ${type}: ${id}`);
}

function openDealModal() { alert('Chức năng thêm ưu đãi đang phát triển'); }
function viewDeal() { alert('Chức năng xem ưu đãi đang phát triển'); }
function editDeal() { alert('Chức năng sửa ưu đãi đang phát triển'); }
function deleteDeal(id) {
    if (confirm('Bạn có chắc muốn xóa ưu đãi này?')) {
        alert('Chức năng xóa ưu đãi đang phát triển');
    }
}
