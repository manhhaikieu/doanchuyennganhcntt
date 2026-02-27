// Hotels/Lodgings Module

// Render Hotels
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
                                    <button class="btn-view" onclick="viewLodging('${hotel.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editLodging('${hotel.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteLodging('${hotel.id}')">Xóa</button>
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

// Render Homestays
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
                                    <button class="btn-view" onclick="viewLodging('${homestay.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editLodging('${homestay.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteLodging('${homestay.id}')">Xóa</button>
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

// Render Motels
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
                                    <button class="btn-view" onclick="viewLodging('${motel.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editLodging('${motel.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteLodging('${motel.id}')">Xóa</button>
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

// View Lodging Detail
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

// Alias functions for specific types
function viewHotel(id) { viewLodging(id); }
function viewHomestay(id) { viewLodging(id); }
function viewMotel(id) { viewLodging(id); }

function editHotel(id) { editLodging(id); }
function editHomestay(id) { editLodging(id); }
function editMotel(id) { editLodging(id); }

function deleteHotel(id) { deleteLodging(id); }
function deleteHomestay(id) { deleteLodging(id); }
function deleteMotel(id) { deleteLodging(id); }

// Edit Lodging (placeholder - can be expanded)
function editLodging(id) {
    alert('Chức năng sửa khách sạn đang được phát triển');
}

// Delete Lodging
async function deleteLodging(id) {
    if (!confirm('Bạn có chắc muốn xóa?')) return;
    
    try {
        const response = await fetch(`${API_BASE}/lodgings/${id}`, {
            method: 'DELETE'
        });
        
        if (!response.ok) throw new Error('Xóa thất bại');
        
        alert('Xóa thành công!');
        // Refresh appropriate list
        if (currentPage === 'hotels') renderHotels();
        else if (currentPage === 'homestays') renderHomestays();
        else if (currentPage === 'motels') renderMotels();
        
    } catch (error) {
        console.error('Error:', error);
        alert('Lỗi: ' + error.message);
    }
}

// Open modals (placeholders)
function openHotelModal() {
    alert('Chức năng thêm khách sạn đang được phát triển');
}

function openHomestayModal() {
    alert('Chức năng thêm homestay đang được phát triển');
}

function openMotelModal() {
    alert('Chức năng thêm motel đang được phát triển');
}
