// API base URL - Relative path works everywhere because Frontend and Backend are on the same port (5000)
const API_URL = '/api';

console.log('SimpleStorage API Target:', API_URL);

// Global state
const getSafeToken = () => {
    const t = localStorage.getItem('token');
    return (t && t !== 'null' && t !== 'undefined') ? t : null;
};

const state = {
    user: (() => {
        try { return JSON.parse(localStorage.getItem('user')); } catch { return null; }
    })(),
    token: getSafeToken(),
    currentFolderId: null,
    folderStack: [],
};

// Sync cookie for file previews
if (state.token) {
    document.cookie = "token=" + state.token + "; path=/; max-age=86400";
}

// =====================
// THEME
// =====================
function applyTheme() {
    const saved = localStorage.getItem('theme') || 'light';
    document.documentElement.setAttribute('data-theme', saved);
}

function toggleTheme() {
    const cur = document.documentElement.getAttribute('data-theme') || 'light';
    const next = cur === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-theme', next);
    localStorage.setItem('theme', next);
}


// =====================
// SIDEBAR TOGGLE (Overlay mode)
// =====================
function toggleSidebar() {
    const aside = document.getElementById('sidebar');
    if (!aside) return;
    if (aside.classList.contains('expanded')) closeSidebar();
    else openSidebar();
}

function openSidebar() {
    const aside = document.getElementById('sidebar');
    let backdrop = document.querySelector('.sidebar-backdrop');
    if (!backdrop) {
        backdrop = document.createElement('div');
        backdrop.className = 'sidebar-backdrop';
        backdrop.onclick = closeSidebar;
        document.body.appendChild(backdrop);
    }
    if (aside) aside.classList.add('expanded');
    if (backdrop) backdrop.classList.add('visible');
}

function closeSidebar() {
    const aside = document.getElementById('sidebar');
    const backdrop = document.querySelector('.sidebar-backdrop');
    if (aside) aside.classList.remove('expanded');
    if (backdrop) backdrop.classList.remove('visible');
}

// Close sidebar when a nav link is clicked on mobile
document.addEventListener('click', (e) => {
    const link = e.target.closest('.nav-link[href]');
    if (link && window.innerWidth <= 768) closeSidebar();
});


// =====================
// AUTH
// =====================
document.addEventListener('DOMContentLoaded', () => {
    applyTheme();

    // Create sidebar backdrop
    if (!document.querySelector('.sidebar-backdrop')) {
        const backdrop = document.createElement('div');
        backdrop.className = 'sidebar-backdrop';
        backdrop.onclick = closeSidebar;
        document.body.appendChild(backdrop);
    }

    const path = window.location.pathname.toLowerCase();
    const fileName = path.split('/').pop() || 'index.html';

    const isAuthPage = fileName === 'login.html' || fileName === 'register.html';
    const isPublicPage = fileName === 'index.html' || fileName === 'posts.html' || path === '/' || path.endsWith('/');

    if (state.token && isAuthPage) { window.location.replace('dashboard.html'); return; }
    if (!state.token && !isAuthPage && !isPublicPage) { window.location.replace('login.html'); return; }

    // Sidebar/UI visibility
    if (state.token) {
        document.querySelectorAll('.guest-only').forEach(el => el.classList.add('hidden'));
        document.querySelectorAll('.logout-only').forEach(el => el.classList.remove('hidden'));
    } else {
        document.querySelectorAll('.guest-only').forEach(el => el.classList.remove('hidden'));
        document.querySelectorAll('.logout-only').forEach(el => el.classList.add('hidden'));
        document.querySelectorAll('.nav-link').forEach(el => {
            const href = el.getAttribute('href') || '';
            if (href !== 'index.html' && !el.onclick) el.classList.add('hidden');
        });
    }

    // Admin role check (handles string or object)
    const rawRole = state.user?.role;
    const roleStr = (typeof rawRole === 'object' ? (rawRole?.name || rawRole?.roleName || '') : (rawRole || '')).toUpperCase();
    if (roleStr === 'ADMIN') {
        document.querySelectorAll('.admin-only').forEach(el => el.classList.remove('hidden'));
    } else {
        document.querySelectorAll('.admin-only').forEach(el => el.classList.add('hidden'));
    }

    // Dynamic logout button for public pages
    const logoutBtn = document.getElementById('logoutBtn');
    if (logoutBtn && !state.token) {
        logoutBtn.textContent = 'Login';
        logoutBtn.onclick = () => window.location.href = 'login.html';
        logoutBtn.style.color = 'var(--primary-color)';
    }

    const loginForm = document.getElementById('loginForm');
    if (loginForm) loginForm.addEventListener('submit', handleLogin);

    if (document.getElementById('fileList')) loadFiles();
});

async function handleLogin(e) {
    e.preventDefault();
    const username = document.getElementById('username').value;
    const password = document.getElementById('password').value;
    const errEl = document.getElementById('errorMessage');

    try {
        const res = await fetch(`${API_URL}/auth/login`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username, password })
        });
        const data = await res.json();
        if (res.ok) {
            localStorage.setItem('token', data.token);
            document.cookie = "token=" + data.token + "; path=/; max-age=86400";
            localStorage.setItem('user', JSON.stringify(data.user));
            window.location.replace('dashboard.html');
        } else {
            errEl.textContent = data.message || 'Invalid credentials';
            errEl.classList.remove('hidden');
        }
    } catch {
        errEl.textContent = 'Cannot connect to server';
        errEl.classList.remove('hidden');
    }
}

function logout() {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    document.cookie = "token=; path=/; expires=Thu, 01 Jan 1970 00:00:00 UTC;";
    window.location.replace('login.html');
}

// =====================
// FILE MANAGER
// =====================
let currentView = localStorage.getItem('fileView') || 'list';

function setView(v) {
    currentView = v;
    localStorage.setItem('fileView', v);
    document.querySelectorAll('.view-btn').forEach(b => b.classList.toggle('active', b.dataset.view === v));
    renderCurrentFiles();
}

let _currentFolders = [];
let _currentFiles = [];
let _sortBy = 'name';
let _sortDir = 1;
let _cutItem = null;   // { item, type } for cut/paste
let _inTrashView = false;

async function loadFiles() {
    _inTrashView = false;
    updatePasteBtn();
    const folderId = state.currentFolderId;
    const token = localStorage.getItem('token');
    const url = folderId ? `${API_URL}/files?folderId=${folderId}` : `${API_URL}/files`;

    try {
        const res = await fetch(url, { headers: { 'Authorization': `Bearer ${token}` } });
        const data = await res.json();
        _currentFolders = data.folders || [];
        _currentFiles = data.files || [];
        renderCurrentFiles();
        renderBreadcrumb();
        loadStorageInfo();
    } catch {
        document.getElementById('fileList').innerHTML = '<p class="text-muted">Error loading files.</p>';
    }
}

async function loadStorageInfo() {
    const token = localStorage.getItem('token');
    if (!token) return;
    const bar = document.getElementById('storageBar');
    const text = document.getElementById('storageText');
    if (!bar && !text) return;
    try {
        const res = await fetch(`${API_URL}/files/storage-info`, { headers: { 'Authorization': `Bearer ${token}` } });
        if (!res.ok) return;
        const { usedBytes, quotaBytes } = await res.json();
        const pct = Math.min(100, Math.round((usedBytes / quotaBytes) * 100));
        if (bar) {
            bar.style.width = pct + '%';
            bar.style.background = pct > 90 ? '#dc2626' : pct > 70 ? '#d97706' : 'var(--primary-color)';
        }
        if (text) text.textContent = `${formatBytes(usedBytes)} / ${formatBytes(quotaBytes)} used (${pct}%)`;
    } catch {}
}

async function loadTrash() {
    _inTrashView = true;
    _cutItem = null;
    updatePasteBtn();
    state.currentFolderId = null;
    state.folderStack = [];
    const token = localStorage.getItem('token');
    const list = document.getElementById('fileList');
    if (!list) return;
    const bc = document.getElementById('breadcrumb');
    if (bc) bc.innerHTML = '<span style="color:var(--error-color)">🗑 Trash</span>';
    try {
        const res = await fetch(`${API_URL}/files/trash`, { headers: { 'Authorization': `Bearer ${token}` } });
        const data = await res.json();
        const files = data.files || [];
        const folders = data.folders || [];
        list.className = '';
        list.style.border = '1px solid var(--border-color)';
        list.style.borderRadius = '8px';
        list.style.overflow = 'hidden';
        list.innerHTML = '';
        if (files.length === 0 && folders.length === 0) {
            list.innerHTML = '<p class="text-muted" style="padding:20px;">🗑 Trash is empty.</p>';
            return;
        }
        const now = Date.now();
        [...folders.map(f => ({...f, _type:'folder'})), ...files.map(f => ({...f, _type:'file'}))].forEach(item => {
            const div = document.createElement('div');
            div.className = 'file-list-item trash-item';
            const name = item.name || item.originalName;
            const trashedMs = item.trashedAt ? new Date(item.trashedAt).getTime() : now;
            const daysLeft = Math.max(0, 30 - Math.floor((now - trashedMs) / 86400000));
            div.innerHTML = `
                <span class="file-icon">${item._type === 'folder' ? '📁' : getFileIcon(item.mimeType||'')}</span>
                <span class="file-name">${name}</span>
                <span class="file-meta" style="color:var(--error-color);font-size:11px;">Deleted in ${daysLeft} day${daysLeft!==1?'s':''}</span>
                <div style="display:flex;gap:6px;margin-left:auto;">
                    <button class="btn btn-sm" onclick="restoreItem(${item.id},'${item._type}')" title="Restore">↩ Restore</button>
                    <button class="btn btn-sm btn-danger" onclick="permanentDeleteItem(${item.id},'${item._type}')" title="Delete forever">🗑 Delete forever</button>
                </div>`;
            list.appendChild(div);
        });
    } catch { list.innerHTML = '<p class="text-muted" style="padding:20px;">Failed to load trash.</p>'; }
}

async function restoreItem(id, type) {
    const url = type === 'folder' ? `${API_URL}/files/folder/${id}/restore` : `${API_URL}/files/${id}/restore`;
    const res = await fetch(url, { method: 'POST', headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` } });
    if (res.ok) { showToast('Restored successfully', 'success'); loadTrash(); }
    else showToast('Restore failed', 'error');
}

async function permanentDeleteItem(id, type) {
    const confirmed = await showConfirmDialog('Delete Forever', 'This action cannot be undone. Delete permanently?', 'Delete Forever', true);
    if (!confirmed) return;
    const url = type === 'folder' ? `${API_URL}/files/folder/${id}/permanent` : `${API_URL}/files/${id}/permanent`;
    const res = await fetch(url, { method: 'DELETE', headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` } });
    if (res.ok) { showToast('Permanently deleted', 'success'); loadTrash(); }
    else showToast('Delete failed', 'error');
}

async function emptyTrash() {
    const confirmed = await showConfirmDialog('Empty Trash', 'Permanently delete all items in trash? This cannot be undone.', 'Empty Trash', true);
    if (!confirmed) return;
    const res = await fetch(`${API_URL}/files/trash/empty`, { method: 'DELETE', headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` } });
    if (res.ok) { showToast('Trash emptied', 'success'); loadTrash(); }
    else showToast('Failed to empty trash', 'error');
}

function updatePasteBtn() {
    const btn = document.getElementById('pasteBtn');
    if (!btn) return;
    if (_cutItem && !_inTrashView) {
        btn.style.display = 'inline-flex';
        btn.textContent = `📋 Paste "${_cutItem.item.name || _cutItem.item.originalName}"`;
    } else {
        btn.style.display = 'none';
    }
}

async function pasteItem() {
    if (!_cutItem) return;
    const { item, type } = _cutItem;
    const targetFolderId = state.currentFolderId || null;
    const url = type === 'folder' ? `${API_URL}/files/folder/${item.id}/move` : `${API_URL}/files/${item.id}/move`;
    const res = await fetch(url, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${localStorage.getItem('token')}` },
        body: JSON.stringify({ targetFolderId })
    });
    if (res.ok) { showToast('Moved successfully', 'success'); _cutItem = null; loadFiles(); }
    else { showToast('Move failed', 'error'); }
}

function sortItems(arr, key, dir, isFolder) {
    return [...arr].sort((a, b) => {
        let va = key === 'date'
            ? new Date(isFolder ? a.createdAt : a.createdAt)
            : (a.name || a.originalName || '').toLowerCase();
        let vb = key === 'date'
            ? new Date(isFolder ? b.createdAt : b.createdAt)
            : (b.name || b.originalName || '').toLowerCase();
        return va < vb ? -dir : va > vb ? dir : 0;
    });
}

function renderCurrentFiles() {
    const list = document.getElementById('fileList');
    if (!list) return;
    list.innerHTML = '';

    const folders = sortItems(_currentFolders, _sortBy, _sortDir, true);
    const files = sortItems(_currentFiles, _sortBy, _sortDir, false);

    if (folders.length === 0 && files.length === 0) {
        list.innerHTML = '<p class="text-muted" style="padding:20px 0;">This folder is empty.</p>';
        return;
    }

    if (currentView === 'grid') {
        list.className = 'file-grid';
        folders.forEach(f => list.appendChild(makeGridItem(f, 'folder')));
        files.forEach(f => list.appendChild(makeGridItem(f, 'file')));
    } else {
        list.className = '';
        list.style.border = '1px solid var(--border-color)';
        list.style.borderRadius = '8px';
        list.style.overflow = 'hidden';
        folders.forEach(f => list.appendChild(makeListItem(f, 'folder')));
        files.forEach(f => list.appendChild(makeListItem(f, 'file')));
    }
}

function makeGridItem(item, type) {
    const div = document.createElement('div');
    div.className = 'file-grid-item';
    const name = item.name || item.originalName;
    const mime = item.mimeType || '';
    const token = localStorage.getItem('token');

    let mediaHtml = '';
    const previewBase = item.storedName ? `/api/files/view/${item.storedName}` : `/api/files/preview/${item.id}`;
    
    if (type === 'file' && mime.startsWith('image/')) {
        mediaHtml = `<img class="file-thumb" src="${previewBase}?token=${token}" alt="${name}" onerror="this.style.display='none';this.nextElementSibling.style.display='block'" loading="lazy">
            <div class="file-icon" style="display:none">${getFileIcon(mime)}</div>`;
    } else if (type === 'file' && mime.startsWith('video/')) {
        mediaHtml = `<video class="file-thumb-video" preload="metadata" muted>
            <source src="${previewBase}?token=${token}#t=0.5">
        </video>
        <div style="position:absolute;top:18px;left:50%;transform:translateX(-50%);font-size:20px;pointer-events:none;">▶️</div>`;
    } else {
        const icon = type === 'folder' ? '📁' : getFileIcon(mime);
        mediaHtml = `<div class="file-icon">${icon}</div>`;
    }

    div.innerHTML = `
        <button class="item-menu-btn" title="More options">⋯</button>
        ${mediaHtml}
        <div class="file-name" title="${name}">${name}</div>
        <div class="file-meta">${type === 'file' ? formatBytes(item.fileSize) : 'Folder'}</div>`;

    div.querySelector('.item-menu-btn').addEventListener('click', (e) => {
        e.stopPropagation();
        showContextMenu(e.clientX, e.clientY, item, type);
    });

    attachItemEvents(div, item, type);
    return div;
}

function makeListItem(item, type) {
    const div = document.createElement('div');
    div.className = 'file-list-item';
    const name = item.name || item.originalName;
    const date = new Date(item.createdAt).toLocaleDateString();
    const mime = item.mimeType || '';
    const token = localStorage.getItem('token');

    let iconHtml = '';
    const previewBase = item.storedName ? `/api/files/view/${item.storedName}` : `/api/files/preview/${item.id}`;

    if (type === 'file' && (mime.startsWith('image/'))) {
        iconHtml = `<img class="file-thumb-small" src="${previewBase}?token=${token}" alt="${name}" onerror="this.outerHTML='<span class=\'file-icon\'>${getFileIcon(mime)}</span>'" loading="lazy">`;
    } else if (type === 'file' && mime.startsWith('video/')) {
        iconHtml = `<span class="file-icon" style="position:relative;">🎬</span>`;
    } else {
        iconHtml = `<span class="file-icon">${type === 'folder' ? '📁' : getFileIcon(mime)}</span>`;
    }

    div.innerHTML = `${iconHtml}
        <span class="file-name">${name}</span>
        <span class="file-meta">${type === 'file' ? formatBytes(item.fileSize) : 'Folder'}</span>
        <span class="file-meta">${date}</span>
        <button class="item-menu-btn" title="More options">⋯</button>`;

    div.querySelector('.item-menu-btn').addEventListener('click', (e) => {
        e.stopPropagation();
        showContextMenu(e.clientX, e.clientY, item, type);
    });

    attachItemEvents(div, item, type);
    return div;
}

function attachItemEvents(el, item, type) {
    let clickCount = 0, clickTimer;

    el.addEventListener('click', () => {
        clickCount++;
        clearTimeout(clickTimer);
        clickTimer = setTimeout(() => {
            if (clickCount >= 2) {
                if (type === 'folder') openFolder(item);
                else previewFile(item);
            }
            clickCount = 0;
        }, 250);
    });

    el.addEventListener('contextmenu', (e) => {
        e.preventDefault();
        showContextMenu(e.clientX, e.clientY, item, type);
    });
}

function openFolder(folder) {
    state.folderStack.push({ id: state.currentFolderId, name: state.currentFolderId ? '...' : 'Home' });
    state.currentFolderId = folder.id;
    loadFiles();
}

function goBack() {
    const prev = state.folderStack.pop();
    state.currentFolderId = prev ? prev.id : null;
    loadFiles();
}

function renderBreadcrumb() {
    const bc = document.getElementById('breadcrumb');
    if (!bc) return;
    bc.innerHTML = '';

    const home = document.createElement('a');
    home.textContent = 'Home';
    home.onclick = () => { state.currentFolderId = null; state.folderStack = []; loadFiles(); };
    bc.appendChild(home);

    state.folderStack.forEach((f, i) => {
        if (!f.id) return;
        bc.appendChild(Object.assign(document.createElement('span'), { className: 'sep', textContent: ' › ' }));
        const a = document.createElement('a');
        a.textContent = f.name || 'Folder';
        a.onclick = () => { state.currentFolderId = f.id; state.folderStack = state.folderStack.slice(0, i); loadFiles(); };
        bc.appendChild(a);
    });

    if (state.currentFolderId) {
        bc.appendChild(Object.assign(document.createElement('span'), { className: 'sep', textContent: ' › ' }));
        bc.appendChild(Object.assign(document.createElement('span'), { textContent: 'Current' }));
    }
}

// Context Menu
let _ctxItem = null, _ctxType = null;

function showContextMenu(x, y, item, type) {
    closeContextMenu();
    _ctxItem = item; _ctxType = type;
    const menu = document.createElement('div');
    menu.className = 'context-menu';
    menu.id = 'contextMenu';
    const isCut = _cutItem && _cutItem.item.id === item.id && _cutItem.type === type;
    const actions = [
        type === 'file' ? { label: '⬇ Download', fn: () => downloadFile(item) } : null,
        type === 'file' ? { label: '👁 Preview', fn: () => previewFile(item) } : null,
        type === 'file' ? { label: '🔗 Share Link', fn: () => shareItem(item) } : null,
        { label: isCut ? '✂ Cut (selected)' : '✂ Cut', fn: () => { _cutItem = { item, type }; updatePasteBtn(); showToast(`"${item.name || item.originalName}" ready to paste`, 'info'); } },
        { label: '✏️ Rename', fn: () => renameItem(item, type) },
        { label: '🗑 Move to Trash', fn: () => deleteItem(item, type), danger: true },
    ].filter(Boolean);

    actions.forEach(a => {
        const el = document.createElement('div');
        el.className = 'context-menu-item' + (a.danger ? ' danger' : '');
        el.textContent = a.label;
        el.onclick = () => { closeContextMenu(); a.fn(); };
        menu.appendChild(el);
    });

    // Temporarily render off-screen to measure
    menu.style.left = '-9999px'; menu.style.top = '-9999px';
    document.body.appendChild(menu);

    const mw = menu.offsetWidth, mh = menu.offsetHeight;
    const vw = window.innerWidth, vh = window.innerHeight;
    const finalX = (x + mw > vw - 8) ? x - mw : x;
    const finalY = (y + mh > vh - 8) ? y - mh : y;
    menu.style.left = finalX + 'px';
    menu.style.top = finalY + 'px';

    setTimeout(() => document.addEventListener('click', closeContextMenu, { once: true }), 0);
}

function closeContextMenu() {
    document.getElementById('contextMenu')?.remove();
}

async function renameItem(item, type) {
    const oldName = item.name || item.originalName;
    const newName = await showPromptDialog('Rename', 'Enter a new name:', oldName, 'New name...');
    if (!newName || newName === oldName) return;
    const url = type === 'folder'
        ? `${API_URL}/files/folder/${item.id}/rename`
        : `${API_URL}/files/${item.id}/rename`;
    await fetch(url, {
        method: 'PATCH',
        headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${localStorage.getItem('token')}` },
        body: JSON.stringify({ name: newName })
    });
    loadFiles();
}

async function deleteItem(item, type) {
    const name = item.name || item.originalName;
    const msg = type === 'folder'
        ? `Move "${name}" and all its contents to trash?`
        : `Move "${name}" to trash?`;
    const confirmed = await showConfirmDialog('Move to Trash', msg, 'Move to Trash', true);
    if (!confirmed) return;
    const url = type === 'folder'
        ? `${API_URL}/files/folder/${item.id}`
        : `${API_URL}/files/${item.id}`;
    const res = await fetch(url, {
        method: 'DELETE',
        headers: { 'Authorization': `Bearer ${localStorage.getItem('token')}` }
    });
    if (res.ok) { showToast('Moved to trash', 'success'); }
    else { showToast('Failed to move to trash', 'error'); }
    loadFiles();
}

async function shareItem(item) {
    const overlay = document.createElement('div');
    overlay.className = 'modal-overlay';

    // slug-based URL (no extension), fallback to ID-based
    const shareUrl = item.storedName 
        ? `${window.location.origin}${API_URL}/files/d/${item.storedName}`
        : `${window.location.origin}${API_URL}/files/download/${item.id}`;

    overlay.innerHTML = `<div class="modal-box" style="padding:24px;width:400px;">
        <h3 style="margin-bottom:16px;">Share File</h3>
        <p class="text-muted" style="font-size:13px;margin-bottom:12px;">Choose visibility — changes apply instantly:</p>
        
        <div style="display:flex;flex-direction:column;gap:8px;margin-bottom:20px;">
            <label class="btn btn-sm" style="display:flex;align-items:center;gap:10px;cursor:pointer;justify-content:flex-start;">
                <input type="radio" name="vis" value="public" ${item.visibility === 'public' ? 'checked' : ''}>
                <span>🌍 Public <span class="text-muted" style="font-size:11px;">(Anyone with link)</span></span>
            </label>
            <label class="btn btn-sm" style="display:flex;align-items:center;gap:10px;cursor:pointer;justify-content:flex-start;">
                <input type="radio" name="vis" value="internal" ${item.visibility === 'internal' ? 'checked' : ''}>
                <span>🔐 Internal <span class="text-muted" style="font-size:11px;">(Logged-in users only)</span></span>
            </label>
            <label class="btn btn-sm" style="display:flex;align-items:center;gap:10px;cursor:pointer;justify-content:flex-start;">
                <input type="radio" name="vis" value="private" ${(!item.visibility || item.visibility === 'private') ? 'checked' : ''}>
                <span>🔒 Private <span class="text-muted" style="font-size:11px;">(Only you)</span></span>
            </label>
        </div>

        <p class="text-muted" style="font-size:12px;margin-bottom:6px;">Share Link:</p>
        <div style="display:flex;gap:6px;margin-bottom:20px;">
            <input type="text" id="shareLinkInput" class="input-field" value="${shareUrl}" readonly 
                style="margin:0;font-family:monospace;font-size:11px;flex:1;background:var(--bg-color);cursor:text;" onclick="this.select()">
            <button class="btn btn-sm" id="copyShareBtn">📋 Copy</button>
        </div>

        <button id="doneShareBtn" class="btn btn-primary" style="width:100%;">Done</button>
    </div>`;

    document.body.appendChild(overlay);

    // Copy link handler
    overlay.querySelector('#copyShareBtn').onclick = async () => {
        const input = overlay.querySelector('#shareLinkInput');
        input.select();
        try {
            if (navigator.clipboard && navigator.clipboard.writeText) {
                await navigator.clipboard.writeText(input.value);
            } else {
                document.execCommand('copy');
            }
            showToast('Link copied!', 'success');
        } catch (err) {
            showToast('Failed to copy — please copy manually', 'error');
        }
    };

    // Auto-save when any radio is clicked
    const autoSave = async (vis) => {
        const res = await fetch(`${API_URL}/files/${item.id}/visibility`, {
            method: 'PATCH',
            headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${localStorage.getItem('token')}` },
            body: JSON.stringify({ visibility: vis })
        });
        if (res.ok) {
            item.visibility = vis; // update local state
            showToast(`Visibility set to ${vis}`, 'success');
        } else {
            showToast('Failed to update visibility', 'error');
        }
    };

    overlay.querySelectorAll('input[name="vis"]').forEach(radio => {
        radio.addEventListener('change', () => autoSave(radio.value));
    });

    // Done = close + reload
    overlay.querySelector('#doneShareBtn').onclick = () => {
        overlay.remove();
        loadFiles();
    };

    // Click outside to close
    overlay.addEventListener('click', e => { if (e.target === overlay) { overlay.remove(); loadFiles(); } });
}

// File Preview Modal
function previewFile(file) {
    const mime = file.mimeType || '';
    const token = localStorage.getItem('token');
    const url = file.storedName 
        ? `${API_URL}/files/view/${file.storedName}?token=${token || ''}`
        : `${API_URL}/files/preview/${file.id}?token=${token || ''}`;
    const overlay = document.createElement('div');
    overlay.className = 'modal-overlay';

    let content = '';
    if (mime.startsWith('image/')) {
        content = `<img src="${url}?t=${Date.now()}" style="max-width:85vw;max-height:85vh;display:block;border-radius:6px;object-fit:contain;" />`;
    } else if (mime.startsWith('video/')) {
        content = `<video controls style="max-width:85vw;max-height:85vh;display:block;"><source src="${url}"></video>`;
    } else if (mime.startsWith('audio/')) {
        content = `<div style="padding:30px;"><audio controls style="width:400px;max-width:80vw;"><source src="${url}"></audio></div>`;
    } else if (mime === 'application/pdf') {
        content = `<iframe src="${url}" style="width:85vw;height:85vh;border:none;display:block;"></iframe>`;
    } else if (mime.startsWith('text/')) {
        content = `<iframe src="${url}" style="width:70vw;height:75vh;border:none;display:block;background:#fff;padding:8px;"></iframe>`;
    } else {
        content = `<div style="padding:40px;text-align:center;">
            <p style="margin-bottom:16px;color:var(--muted-color);">No preview for this file type.</p>
            <a href="${url}" class="btn btn-primary" download="${file.id}">⬇ Download</a>
        </div>`;
    }

    overlay.innerHTML = `<div class="modal-box">
        <button class="modal-close" onclick="this.closest('.modal-overlay').remove()">✕</button>
        ${content}
    </div>`;
    overlay.onclick = e => { if (e.target === overlay) overlay.remove(); };
    document.body.appendChild(overlay);
}

// Upload with progress
async function uploadFileWithProgress(file, folderId) {
    const container = document.getElementById('uploadList');

    const row = document.createElement('div');
    row.className = 'upload-progress';
    row.innerHTML = `<span style="font-size:13px;min-width:120px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${file.name}</span>
        <div class="upload-progress-bar-container"><div class="upload-progress-bar" style="width:0%"></div></div>
        <span class="pct text-muted" style="font-size:12px;min-width:36px;">0%</span>`;
    container?.appendChild(row);

    const bar = row.querySelector('.upload-progress-bar');
    const pct = row.querySelector('.pct');

    return new Promise((resolve) => {
        const xhr = new XMLHttpRequest();
        const formData = new FormData();
        formData.append('file', file);
        if (folderId) formData.append('folderId', folderId);

        xhr.upload.addEventListener('progress', e => {
            if (e.lengthComputable) {
                const p = Math.round((e.loaded / e.total) * 100);
                bar.style.width = p + '%';
                pct.textContent = p + '%';
            }
        });

        xhr.addEventListener('load', async () => {
            if (xhr.status === 200) {
                bar.style.background = '#16a34a';
                pct.textContent = '✓';
            } else {
                bar.style.background = '#dc2626';
                pct.textContent = '✗';
                let msg = xhr.responseText;
                try { msg = JSON.parse(xhr.responseText).message || msg; } catch { }
                showToast(msg, 'error');
            }
            setTimeout(() => row.remove(), 2000);
            resolve();
        });

        xhr.addEventListener('error', () => {
            bar.style.background = '#dc2626';
            pct.textContent = 'Error';
            setTimeout(() => row.remove(), 2000);
            resolve();
        });

        xhr.open('POST', `${API_URL}/files/upload`);
        xhr.setRequestHeader('Authorization', `Bearer ${localStorage.getItem('token')}`);
        xhr.send(formData);
    });
}

// Toast notification
function showToast(msg, type = 'info') {
    const t = document.createElement('div');
    t.style.cssText = `position:fixed;bottom:20px;right:20px;z-index:99999;padding:12px 18px;border-radius:8px;font-size:13px;
        background:${type === 'error' ? '#dc2626' : type === 'success' ? '#16a34a' : '#2563eb'};color:#fff;
        box-shadow:0 4px 12px rgba(0,0,0,0.15);max-width:320px;`;
    t.textContent = msg;
    document.body.appendChild(t);
    setTimeout(() => t.remove(), 3500);
}

// Helpers
function formatBytes(bytes, dec = 1) {
    if (!bytes || bytes === 0) return '0 B';
    const k = 1024, sizes = ['B', 'KB', 'MB', 'GB'];
    const i = Math.floor(Math.log(bytes) / Math.log(k));
    return parseFloat((bytes / Math.pow(k, i)).toFixed(dec)) + ' ' + sizes[i];
}

function getFileIcon(mime = '') {
    if (mime.startsWith('image/')) return '🖼';
    if (mime.startsWith('video/')) return '🎬';
    if (mime.startsWith('audio/')) return '🎵';
    if (mime === 'application/pdf') return '📕';
    if (mime.includes('zip') || mime.includes('rar')) return '📦';
    if (mime.includes('text/')) return '📄';
    return '📄';
}

function downloadFile(item) {
    const token = localStorage.getItem('token');
    const id = typeof item === 'object' ? item.id : item;
    window.open(`${API_URL}/files/download/${id}?token=${token || ''}`, '_blank');
}

// =====================
// CUSTOM DIALOG UTILITIES (replaces browser confirm/prompt)
// =====================

/**
 * Custom confirm dialog — returns Promise<boolean>
 * @param {string} title - Dialog title
 * @param {string} message - Body message
 * @param {string} confirmText - Confirm button label
 * @param {boolean} isDanger - Red confirm button if true
 */
function showConfirmDialog(title, message, confirmText = 'Confirm', isDanger = false) {
    return new Promise(resolve => {
        const overlay = document.createElement('div');
        overlay.className = 'dialog-overlay';
        overlay.innerHTML = `
            <div class="dialog-box">
                <h3 style="margin-bottom:10px;font-size:1rem;">${title}</h3>
                <p style="font-size:14px;color:var(--muted-color);margin-bottom:4px;">${message}</p>
                <div class="dialog-actions">
                    <button id="dlg-cancel" class="btn">Cancel</button>
                    <button id="dlg-confirm" class="btn ${isDanger ? 'btn-danger' : 'btn-primary'}">${confirmText}</button>
                </div>
            </div>`;
        document.body.appendChild(overlay);
        overlay.querySelector('#dlg-cancel').onclick = () => { overlay.remove(); resolve(false); };
        overlay.querySelector('#dlg-confirm').onclick = () => { overlay.remove(); resolve(true); };
        overlay.addEventListener('click', e => { if (e.target === overlay) { overlay.remove(); resolve(false); } });
        // Focus confirm button for keyboard accessibility
        setTimeout(() => overlay.querySelector('#dlg-confirm').focus(), 50);
    });
}

/**
 * Custom prompt dialog — returns Promise<string|null>
 * @param {string} title - Dialog title
 * @param {string} message - Body message
 * @param {string} defaultValue - Pre-filled input value
 * @param {string} placeholder - Input placeholder
 */
function showPromptDialog(title, message, defaultValue = '', placeholder = '') {
    return new Promise(resolve => {
        const overlay = document.createElement('div');
        overlay.className = 'dialog-overlay';
        overlay.innerHTML = `
            <div class="dialog-box">
                <h3 style="margin-bottom:10px;font-size:1rem;">${title}</h3>
                <p style="font-size:14px;color:var(--muted-color);margin-bottom:10px;">${message}</p>
                <input id="dlg-input" class="input-field" type="text" value="${defaultValue}" placeholder="${placeholder}" style="margin-bottom:4px;">
                <div class="dialog-actions">
                    <button id="dlg-cancel" class="btn">Cancel</button>
                    <button id="dlg-confirm" class="btn btn-primary">OK</button>
                </div>
            </div>`;
        document.body.appendChild(overlay);
        const input = overlay.querySelector('#dlg-input');
        const confirm = () => { const v = input.value.trim(); overlay.remove(); resolve(v || null); };
        overlay.querySelector('#dlg-cancel').onclick = () => { overlay.remove(); resolve(null); };
        overlay.querySelector('#dlg-confirm').onclick = confirm;
        input.addEventListener('keydown', e => { if (e.key === 'Enter') confirm(); if (e.key === 'Escape') { overlay.remove(); resolve(null); } });
        overlay.addEventListener('click', e => { if (e.target === overlay) { overlay.remove(); resolve(null); } });
        setTimeout(() => { input.focus(); input.select(); }, 50);
    });
}
