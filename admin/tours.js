// Tours Module

// Render Tours List
async function renderTours() {
    console.log('renderTours called');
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
                                    <button class="btn-view" onclick="viewTour('${tour.id}')">Chi tiết</button>
                                    <button class="btn-edit" onclick="editTour('${tour.id}')">Sửa</button>
                                    <button class="btn-delete" onclick="deleteTour('${tour.id}')">Xóa</button>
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

// View Tour Detail
function viewTour(tourId) {
    console.log('viewTour called with id:', tourId);
    console.log('currentData:', currentData);
    const tour = currentData.find(t => t.id === tourId);
    console.log('Found tour:', tour);
    if (!tour) {
        console.error('Tour not found:', tourId);
        alert('Không tìm thấy tour với ID: ' + tourId);
        return;
    }
    const itineraryObj = typeof tour.itinerary === 'string' ? (JSON.parse(tour.itinerary || '{}')) : (tour.itinerary || {});
    const itineraryHTML = renderItineraryHTML(itineraryObj);
    console.log('Calling showModal...');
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

// Open Add Tour Modal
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
                    const imagePath = imageUrl ? toRelativePath(imageUrl) : null;
                    if (title) {
                        activities.push({
                            title,
                            time: time || 'Cả ngày',
                            image: imagePath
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

// Edit Tour
function editTour(tourId) {
    console.log('editTour called with id:', tourId);
    console.log('currentData:', currentData);
    const tour = currentData.find(t => t.id === tourId);
    console.log('Found tour:', tour);
    if (!tour) {
        console.error('Tour not found:', tourId);
        alert('Không tìm thấy tour với ID: ' + tourId);
        return;
    }
    const itineraryObj = typeof tour.itinerary === 'string' ? (JSON.parse(tour.itinerary || '{}')) : (tour.itinerary || {});
    let selectedFiles = [];
    showModal('tour-edit', 'Sửa Tour', `
        <form id="tourEditForm" class="modal-form">
            <div class="form-group">
                <label>Tên Tour *</label>
                <input type="text" name="name" value="${tour.title}" required>
            </div>
            <div class="form-group">
                <label>Mô tả</label>
                <textarea name="description" rows="3">${tour.description || ''}</textarea>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Địa điểm *</label>
                    <input type="text" name="destination" value="${tour.destination || ''}" required>
                </div>
                <div class="form-group">
                    <label>Thời gian *</label>
                    <input type="text" name="duration" value="${tour.duration || calculateDuration(itineraryObj)}" required>
                </div>
            </div>
            <div class="form-row">
                <div class="form-group">
                    <label>Giá (VNĐ) *</label>
                    <input type="number" name="price" value="${tour.price}" required>
                </div>
                <div class="form-group">
                    <label>Danh mục</label>
                    <input type="text" name="categoryId" value="${tour.category || 'cat_day_tour'}">
                </div>
            </div>
            <div class="form-group">
                <label>Thay ảnh (tùy chọn)</label>
                <input type="file" id="tourEditImageInput" accept="image/*" multiple style="margin-bottom:10px;">
                <div id="editImagePreviewContainer" style="display:flex; gap:10px; flex-wrap:wrap; margin-top:10px;"></div>
                <small>Nếu không chọn ảnh mới sẽ giữ ảnh cũ.</small>
            </div>
            <div class="form-group">
                <label>Lịch trình</label>
                <div id="editItineraryContainer"></div>
                <button type="button" class="btn-secondary" onclick="addItineraryDayEdit()" style="margin-top:8px;">+ Thêm ngày</button>
            </div>
            <div class="form-actions">
                <button type="button" class="btn-secondary" onclick="closeModal()">Hủy</button>
                <button type="submit" class="btn-primary">Lưu</button>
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
                div.innerHTML = `<img src="${dataUrl}" style="width:100px; height:100px; object-fit:cover; border-radius:4px;">${index===0?'<small style="position:absolute; top:0; left:0; background:#1976D2; color:#fff; padding:2px 6px; font-size:10px;">Đại diện</small>':''}`;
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
                    const imgPath = img ? toRelativePath(img) : null;
                    if (title) acts.push({ title, time: time||'Cả ngày', image: imgPath });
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

// Delete Tour
async function deleteTour(id) {
    console.log('deleteTour called with id:', id);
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

// Itinerary Helpers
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
    addActivityRow(dayDiv);
}

function addActivityRow(dayDiv) {
    const activitiesContainer = dayDiv.querySelector('.activities-container');
    const row = document.createElement('div');
    row.className = 'activity-row';
    row.style.cssText = 'border:1px solid #ddd; padding:8px; border-radius:6px; margin-top:8px; background:#fafafa;';
    row.innerHTML = `
        <div style="display:flex; gap:8px; flex-wrap:wrap; align-items:center;">
            <input type="text" name="activity_title" placeholder="Tiêu đề hoạt động" style="flex:1; min-width:160px;">
            <input type="text" name="activity_time" placeholder="Thời gian (VD: 08:00)" style="width:140px;">
            <input type="hidden" name="activity_image">
            <label style="display:inline-flex; align-items:center; gap:8px; cursor:pointer;">
                <span class="btn-secondary" style="padding:4px 8px; font-size:12px;">Chọn ảnh</span>
                <input type="file" accept="image/*" style="display:none;" class="activity-image-input">
            </label>
            <img class="activity-image-preview" src="" alt="preview" style="width:72px; height:48px; object-fit:cover; border-radius:4px; display:none; border:1px solid #ddd;"/>
            <button type="button" class="btn-delete" style="padding:4px 8px; font-size:12px;" onclick="this.closest('.activity-row').remove()">Xóa</button>
        </div>
    `;
    activitiesContainer.appendChild(row);

    // Wire up image input uploader for this row
    const fileInput = row.querySelector('.activity-image-input');
    const hiddenPath = row.querySelector('input[name="activity_image"]');
    const preview = row.querySelector('.activity-image-preview');
    fileInput.addEventListener('change', async (e) => {
        const file = e.target.files[0];
        if (!file) return;
        try {
            // Show local preview immediately
            createImagePreview(file).then(dataUrl => {
                preview.src = dataUrl; preview.style.display = 'block';
            });
            // Upload to server
            const res = await uploadImage(file, 'tours');
            hiddenPath.value = res.path; // store relative path e.g. tours/file-xxx.jpg
        } catch (err) {
            console.error('Upload activity image failed:', err);
            alert('Tải ảnh hoạt động thất bại');
            preview.style.display = 'none';
            hiddenPath.value = '';
        }
    });
}

function renderItineraryHTML(itinerary) {
    const dayKeys = Object.keys(itinerary || {}).filter(k => k.startsWith('day'));
    if (dayKeys.length === 0) return '<p><strong>Lịch trình:</strong> Chưa có</p>';
    let html = `<div style="margin-top:12px;"><strong>Lịch trình (${dayKeys.length} ngày):</strong>`;
    dayKeys.sort((a,b) => parseInt(a.replace('day','')) - parseInt(b.replace('day','')));
    dayKeys.forEach(dayKey => {
        html += `<div style="margin-top:8px; padding:8px; border:1px solid #e0e0e0; border-radius:6px; background:#f9f9f9;">`;
        html += `<div style="font-weight:600; margin-bottom:4px;">${dayKey.replace('day','Ngày ')}</div>`;
        const activities = itinerary[dayKey] || [];
        activities.forEach(act => {
            html += `<div style="display:flex; gap:8px; align-items:center; margin:4px 0;">`;
            html += `<div style="width:70px; font-size:12px; color:#555;">${act.time || ''}</div>`;
            html += `<div style="flex:1;">${act.title}</div>`;
            if (act.image) {
                const img = (typeof act.image === 'string' ? act.image : '').trim();
                const isAbsolute = /^https?:\/\//i.test(img);
                const cleaned = img.replace(/^\/?uploads\/?/i, '');
                const url = isAbsolute ? img : `${window.location.origin}/uploads/${cleaned}`;
                html += `<a href="${url}" target="_blank" style="font-size:11px; color:#1976D2;">Ảnh</a>`;
            }
            html += `</div>`;
        });
        html += `</div>`;
    });
    html += `</div>`;
    return html;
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
    dayDiv.innerHTML=`<div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px;"><label style="font-weight:600;">Ngày ${dayNumber}</label><div><button type="button" class="btn-secondary" style="padding:4px 8px; font-size:12px;" onclick="addActivityRowEdit(this.closest('.itinerary-day'))">+ Thêm địa điểm</button><button type="button" class="btn-delete" style="padding:4px 8px; font-size:12px;" onclick="this.closest('.itinerary-day').remove()">Xóa ngày</button></div></div><div class="activities-container"></div>`;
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
    row.innerHTML=`<div style="display:flex; gap:8px; flex-wrap:wrap; align-items:center;"><input type="text" name="activity_title" placeholder="Tiêu đề" value="${activity.title||''}" style="flex:1; min-width:160px;"><input type="text" name="activity_time" placeholder="Thời gian" value="${activity.time||''}" style="width:140px;"><input type="hidden" name="activity_image" value="${activity.image? (activity.image) : ''}"><label style="display:inline-flex; align-items:center; gap:8px; cursor:pointer;"><span class="btn-secondary" style="padding:4px 8px; font-size:12px;">Chọn ảnh</span><input type="file" accept="image/*" style="display:none;" class="activity-image-input"></label><img class="activity-image-preview" src="${activity.image||''}" alt="preview" style="width:72px; height:48px; object-fit:cover; border-radius:4px; ${activity.image?'display:block;':'display:none;'} border:1px solid #ddd;"/><button type="button" class="btn-delete" style="padding:4px 8px; font-size:12px;" onclick="this.closest('.activity-row').remove()">Xóa</button></div>`;
    cont.appendChild(row);

    // Wire uploader for edit row
    const fileInput = row.querySelector('.activity-image-input');
    const hiddenPath = row.querySelector('input[name="activity_image"]');
    const preview = row.querySelector('.activity-image-preview');
    // If existing image, normalize to full URL for preview
    if (hiddenPath.value) {
        const val = hiddenPath.value.trim();
        const isAbs = /^https?:\/\//i.test(val);
        const cleaned = val.replace(/^\/?uploads\/?/i, '');
        preview.src = isAbs ? val : `${window.location.origin}/uploads/${cleaned}`;
        preview.style.display = 'block';
    }
    fileInput.addEventListener('change', async (e) => {
        const file = e.target.files[0];
        if (!file) return;
        try {
            createImagePreview(file).then(dataUrl => { preview.src = dataUrl; preview.style.display='block'; });
            const res = await uploadImage(file, 'tours');
            hiddenPath.value = res.path;
        } catch (err) {
            console.error('Upload activity image failed:', err);
            alert('Tải ảnh hoạt động thất bại');
            preview.style.display='none';
            hiddenPath.value='';
        }
    });
}
