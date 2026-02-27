// Utility Functions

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

function showModal(id, title, content) {
    console.log('showModal called with title:', title);
    closeModal(); // Close any existing modal first
    
    const modal = document.createElement('div');
    modal.className = 'modal';
    console.log('Setting modal innerHTML...');
    modal.innerHTML = `
        <div class="modal-content">
            <div class="modal-header">
                <h3>${title}</h3>
                <button class="modal-close" onclick="closeModal()">×</button>
            </div>
            <div class="modal-body">
                ${content}
            </div>
        </div>
    `;
    
    document.body.appendChild(modal);
    // Trigger visible state per CSS (.modal.show { display:flex })
    modal.classList.add('show');
    console.log('Modal appended to body');
    
    // Close on backdrop click
    modal.addEventListener('click', (e) => {
        if (e.target === modal) closeModal();
    });
}

function closeModal() {
    const modal = document.querySelector('.modal');
    if (modal) modal.remove();
}

// Image upload helper
async function uploadImage(file, type = 'tours') {
    const formData = new FormData();
    formData.append('image', file);
    formData.append('type', type);
    
    const response = await fetch(`${API_BASE}/media/upload`, {
        method: 'POST',
        body: formData
    });
    
    if (!response.ok) {
        throw new Error('Upload failed');
    }
    
    return await response.json();
}

// Create image preview from file
function createImagePreview(file) {
    return new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = (e) => resolve(e.target.result);
        reader.onerror = reject;
        reader.readAsDataURL(file);
    });
}

// Calculate duration from itinerary
function calculateDuration(itinerary) {
    if (!itinerary) return '';
    const days = Object.keys(itinerary).filter(k => k.startsWith('day')).length;
    return days ? `${days} ngày ${days - 1} đêm` : '';
}

// Convert full URL to relative path
function toRelativePath(url) {
    if (!url) return '';
    let out = url;
    out = out.replace('http://localhost:4000/uploads/', '');
    out = out.replace('http://10.0.2.2:4000/uploads/', '');
    out = out.replace(/^\/?uploads\//i, '');
    return out;
}
