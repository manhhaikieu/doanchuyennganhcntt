// Upload helper for admin dashboard
const UPLOAD_API_BASE = 'http://localhost:4000';

/**
 * Upload image file to server
 * @param {File} file - Image file from input
 * @param {string} type - Type of upload (tours, hotels, homestays, motels, flights)
 * @returns {Promise<{url: string, path: string}>} - Upload result with URL and path
 */
async function uploadImage(file, type = 'tours') {
    if (!file) {
        throw new Error('No file provided');
    }

    // Validate file type
    const allowedTypes = ['image/jpeg', 'image/jpg', 'image/png', 'image/gif', 'image/webp'];
    if (!allowedTypes.includes(file.type)) {
        throw new Error('Chỉ chấp nhận file ảnh (jpeg, jpg, png, gif, webp)');
    }

    // Validate file size (10MB max)
    const maxSize = 10 * 1024 * 1024;
    if (file.size > maxSize) {
        throw new Error('File quá lớn. Tối đa 10MB');
    }

    const formData = new FormData();
    formData.append('file', file);
    formData.append('type', type);

    try {
        const response = await fetch(`${UPLOAD_API_BASE}/media/upload`, {
            method: 'POST',
            body: formData
        });

        if (!response.ok) {
            const error = await response.json();
            throw new Error(error.error || 'Upload failed');
        }

        const result = await response.json();
        return result;
    } catch (error) {
        console.error('Upload error:', error);
        throw error;
    }
}

/**
 * Create image preview from file
 * @param {File} file - Image file
 * @returns {Promise<string>} - Data URL for preview
 */
function createImagePreview(file) {
    return new Promise((resolve, reject) => {
        const reader = new FileReader();
        reader.onload = (e) => resolve(e.target.result);
        reader.onerror = reject;
        reader.readAsDataURL(file);
    });
}

/**
 * Handle image input change and show preview
 * @param {Event} event - Input change event
 * @param {string} previewElementId - ID of preview img element
 * @returns {File|null} - Selected file
 */
function handleImageInput(event, previewElementId) {
    const file = event.target.files[0];
    if (!file) return null;

    // Show preview
    const preview = document.getElementById(previewElementId);
    if (preview) {
        createImagePreview(file).then(dataUrl => {
            preview.src = dataUrl;
            preview.style.display = 'block';
        });
    }

    return file;
}
