// Flights Module

// Render Flights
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
                            <th>Giá vé</th>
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
                                <td>
                                    <button class="btn-view" onclick="viewFlight(${flight.id})">Chi tiết</button>
                                    <button class="btn-edit" onclick="editFlight(${flight.id})">Sửa</button>
                                    <button class="btn-delete" onclick="deleteFlight(${flight.id})">Xóa</button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
        
    } catch (error) {
        console.error('Error loading flights:', error);
        content.innerHTML = `<div class="error">Lỗi tải dữ liệu: ${error.message}</div>`;
    }
}

// View Flight Detail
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

// Placeholder functions
function openFlightModal() {
    alert('Chức năng thêm chuyến bay đang được phát triển');
}

function editFlight(id) {
    alert('Chức năng sửa chuyến bay đang được phát triển');
}

async function deleteFlight(id) {
    if (!confirm('Bạn có chắc muốn xóa chuyến bay này?')) return;
    
    try {
        const response = await fetch(`${API_BASE}/flights/${id}`, {
            method: 'DELETE'
        });
        
        if (!response.ok) throw new Error('Xóa thất bại');
        
        alert('Xóa thành công!');
        renderFlights();
        
    } catch (error) {
        console.error('Error:', error);
        alert('Lỗi: ' + error.message);
    }
}
