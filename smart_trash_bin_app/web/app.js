// ==========================================
// SMARTBIN DASHBOARD — app.js
// ==========================================

const API_BASE = 'https://backend-iot-asep.vercel.app';
const REFRESH_INTERVAL = 15000;

let devicesData = [];
let leafletMap  = null;
let mapMarkers  = [];
let autoRefreshTimer = null;
let selectedWifiDevice = '';
let selectedSsid = '';

// ==========================================
// INIT
// ==========================================
document.addEventListener('DOMContentLoaded', () => {
  loadAllData();
  startAutoRefresh();
});

function startAutoRefresh() {
  if (autoRefreshTimer) clearInterval(autoRefreshTimer);
  autoRefreshTimer = setInterval(() => {
    const activePage = document.querySelector('.page.active')?.id;
    if (activePage === 'page-dashboard' || activePage === 'page-devices') {
      loadAllData(true);
    }
  }, REFRESH_INTERVAL);
}

async function loadAllData(silent = false) {
  if (!silent) showRefreshSpin(true);
  try {
    const [devices, history] = await Promise.all([
      fetchDevices(),
      fetchHistory()
    ]);
    devicesData = devices;
    renderStats(devices);
    renderDeviceCards(devices);
    renderDeviceTable(devices);
    renderHistory(history);
    updateMapMarkers(devices);
    updateSidebar(devices);
    updateLastUpdateTime();
  } catch (err) {
    showToast('Gagal memuat data: ' + err.message, 'error');
  } finally {
    showRefreshSpin(false);
  }
}

async function refreshData() {
  await loadAllData(false);
  showToast('Data berhasil diperbarui!', 'success');
}

// ==========================================
// FETCH
// ==========================================
async function fetchDevices() {
  const res = await fetch(`${API_BASE}/status`);
  if (!res.ok) throw new Error('Gagal mengambil data perangkat.');
  return res.json();
}

async function fetchHistory() {
  const res = await fetch(`${API_BASE}/history?limit=30`);
  if (!res.ok) return [];
  return res.json();
}

async function fetchWifiList(deviceId) {
  const res = await fetch(`${API_BASE}/wifi-list/${deviceId}`);
  if (!res.ok) return [];
  return res.json();
}

// ==========================================
// RENDER: STATS
// ==========================================
function renderStats(devices) {
  const total   = devices.length;
  const online  = devices.filter(d => d.status === 'online').length;
  const offline = devices.filter(d => d.status === 'offline').length;
  const full    = devices.filter(d => d.fill_level >= 90).length;

  animateNumber('stat-total',   total);
  animateNumber('stat-online',  online);
  animateNumber('stat-offline', offline);
  animateNumber('stat-full',    full);
}

function animateNumber(id, target) {
  const el = document.getElementById(id);
  if (!el) return;
  const start = parseInt(el.textContent) || 0;
  const diff  = target - start;
  const steps = 20;
  let step = 0;
  const timer = setInterval(() => {
    step++;
    el.textContent = Math.round(start + diff * (step / steps));
    if (step >= steps) clearInterval(timer);
  }, 20);
}

// ==========================================
// RENDER: DEVICE CARDS
// ==========================================
function renderDeviceCards(devices) {
  const grid = document.getElementById('device-grid');
  if (!devices.length) {
    grid.innerHTML = `<div class="loading-placeholder"><span style="font-size:36px">📦</span><p>Belum ada perangkat yang terdaftar.</p></div>`;
    return;
  }
  grid.innerHTML = devices.map(d => deviceCardHTML(d)).join('');
}

function deviceCardHTML(d) {
  const fillClass = d.fill_level >= 90 ? 'fill-full' : d.fill_level >= 50 ? 'fill-half' : 'fill-normal';
  const statusLabel = d.status === 'online' ? 'Online' : d.status === 'offline' ? 'Offline' : 'Error';
  const aiClass = d.ai_result?.toLowerCase().includes('organik') && !d.ai_result?.toLowerCase().includes('non') 
    ? 'organik' 
    : d.ai_result && d.ai_result !== '-' 
      ? 'non-organik' 
      : 'unknown';

  const batteryBar = d.battery ? `${d.battery}%` : 'N/A';
  const gpsText = d.latitude && d.latitude !== 0 
    ? `${d.latitude.toFixed(4)}, ${d.longitude.toFixed(4)}` 
    : 'Belum terkunci';

  return `
  <div class="device-card status-${d.status}">
    <div class="device-card-header">
      <div>
        <div class="device-id">${d.device_id}</div>
        <div class="device-id-sub">Smart Trash Bin</div>
      </div>
      <span class="status-pill ${d.status}">${statusLabel}</span>
    </div>

    <div class="fill-section ${fillClass}">
      <div class="fill-label-row">
        <span class="fill-label">Kapasitas</span>
        <span class="fill-value">${d.fill_level ?? 0}%</span>
      </div>
      <div class="fill-bar-bg">
        <div class="fill-bar-fill" style="width: ${d.fill_level ?? 0}%"></div>
      </div>
    </div>

    <div class="device-info-grid">
      <div class="info-chip">
        <div class="info-chip-label">📡 WiFi</div>
        <div class="info-chip-value">${d.wifi ?? 'N/A'}</div>
      </div>
      <div class="info-chip">
        <div class="info-chip-label">🔋 Baterai</div>
        <div class="info-chip-value">${batteryBar}</div>
      </div>
      <div class="info-chip">
        <div class="info-chip-label">🔧 Servo</div>
        <div class="info-chip-value">${d.servo ?? 'N/A'}</div>
      </div>
      <div class="info-chip">
        <div class="info-chip-label">📍 GPS</div>
        <div class="info-chip-value" style="font-size:10px">${gpsText}</div>
      </div>
    </div>

    <div class="device-card-footer">
      <span class="device-time">🕐 ${formatTime(d.last_update)}</span>
      <span class="ai-badge ${aiClass}">🤖 ${d.ai_result ?? '-'}</span>
    </div>
  </div>`;
}

// ==========================================
// RENDER: DEVICE TABLE
// ==========================================
function renderDeviceTable(devices) {
  const tbody = document.getElementById('device-table-body');
  if (!devices.length) {
    tbody.innerHTML = `<tr><td colspan="8" class="table-loading">Belum ada data perangkat.</td></tr>`;
    return;
  }
  tbody.innerHTML = devices.map(d => `
    <tr>
      <td><strong>${d.device_id}</strong></td>
      <td><span class="status-pill ${d.status}" style="font-size:10px">${d.status}</span></td>
      <td>
        <div style="display:flex;align-items:center;gap:8px">
          <div style="flex:1;background:rgba(255,255,255,0.06);height:6px;border-radius:3px;overflow:hidden;min-width:60px">
            <div style="height:100%;width:${d.fill_level ?? 0}%;background:${(d.fill_level??0)>=90?'#ef4444':(d.fill_level??0)>=50?'#eab308':'#10b981'};border-radius:3px"></div>
          </div>
          <span style="font-size:12px;font-weight:700;color:${(d.fill_level??0)>=90?'#ef4444':(d.fill_level??0)>=50?'#eab308':'#10b981'}">${d.fill_level ?? 0}%</span>
        </div>
      </td>
      <td style="color:#8b5cf6;font-weight:600">${d.ai_result ?? '-'}</td>
      <td style="font-size:11px">${d.latitude && d.latitude!==0 ? `${d.latitude.toFixed(4)}, ${d.longitude.toFixed(4)}` : 'Belum terkunci'}</td>
      <td>${d.battery ? `${d.battery}%` : 'N/A'}</td>
      <td style="font-size:11px;color:#8899b0">${formatTime(d.last_update)}</td>
      <td>
        <button class="btn btn-sm btn-ghost" onclick="showPage('wifi');prefillWifiDevice('${d.device_id}')">📡 WiFi</button>
      </td>
    </tr>
  `).join('');
}

// ==========================================
// RENDER: HISTORY
// ==========================================
function renderHistory(history) {
  const list = document.getElementById('history-list');
  if (!history.length) {
    list.innerHTML = `<div class="loading-placeholder"><span>📋</span><p>Belum ada riwayat event.</p></div>`;
    return;
  }
  list.innerHTML = history.map(h => `
    <div class="history-item">
      <div class="history-icon ${h.event_type ?? 'info'}">
        ${h.event_type === 'warning' ? '🚨' : h.event_type === 'action' ? '⚡' : 'ℹ️'}
      </div>
      <div class="history-body">
        <div class="history-desc">${h.event_description}</div>
        <div class="history-meta">${h.device_id} · ${formatTime(h.timestamp)}</div>
      </div>
    </div>
  `).join('');
}

// ==========================================
// MAP (Leaflet)
// ==========================================
function initMap() {
  if (leafletMap) return;
  leafletMap = L.map('leaflet-map').setView([-6.2, 106.8], 13);
  L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
    attribution: '© OpenStreetMap contributors'
  }).addTo(leafletMap);
}

function updateMapMarkers(devices) {
  if (!leafletMap) return;
  mapMarkers.forEach(m => m.remove());
  mapMarkers = [];

  const validDevices = devices.filter(d => d.latitude && d.latitude !== 0);
  if (!validDevices.length) return;

  validDevices.forEach(d => {
    const color = d.status === 'online' 
      ? (d.fill_level >= 90 ? '#ef4444' : '#10b981') 
      : '#6b7280';
    const icon = L.divIcon({
      className: '',
      html: `<div style="
        width:36px;height:36px;border-radius:50%;
        background:${color};border:3px solid white;
        display:flex;align-items:center;justify-content:center;
        font-size:16px;box-shadow:0 2px 12px rgba(0,0,0,0.4);
        cursor:pointer;
      ">🗑️</div>`,
      iconSize: [36, 36], iconAnchor: [18, 18]
    });
    const marker = L.marker([d.latitude, d.longitude], { icon })
      .bindPopup(`
        <div style="font-family:Inter,sans-serif;min-width:160px">
          <strong style="font-size:14px">${d.device_id}</strong><br>
          <span style="color:${d.status==='online'?'#10b981':'#ef4444'}">${d.status}</span><br>
          Kapasitas: <strong>${d.fill_level}%</strong><br>
          AI: ${d.ai_result ?? '-'}
        </div>
      `)
      .addTo(leafletMap);
    mapMarkers.push(marker);
  });

  if (mapMarkers.length === 1) {
    leafletMap.setView([validDevices[0].latitude, validDevices[0].longitude], 15);
  } else if (mapMarkers.length > 1) {
    const group = L.featureGroup(mapMarkers);
    leafletMap.fitBounds(group.getBounds().pad(0.1));
  }
}

// ==========================================
// WIFI MANAGER
// ==========================================
function populateWifiDeviceSelect() {
  const sel = document.getElementById('wifi-device-select');
  sel.innerHTML = '<option value="">-- Pilih Device --</option>';
  devicesData.forEach(d => {
    const opt = document.createElement('option');
    opt.value = d.device_id;
    opt.textContent = `${d.device_id} (${d.status})`;
    sel.appendChild(opt);
  });
  if (selectedWifiDevice) sel.value = selectedWifiDevice;
}

function prefillWifiDevice(deviceId) {
  selectedWifiDevice = deviceId;
  const sel = document.getElementById('wifi-device-select');
  if (sel) sel.value = deviceId;
}

async function requestWifiScan() {
  const deviceId = document.getElementById('wifi-device-select').value;
  if (!deviceId) { showToast('Pilih perangkat terlebih dahulu.', 'error'); return; }

  selectedWifiDevice = deviceId;
  const btn = document.getElementById('scan-btn');
  btn.disabled = true;
  btn.innerHTML = '<span>⏳</span> Mengirim perintah...';

  try {
    const res = await fetch(`${API_BASE}/scan-wifi`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ device_id: deviceId })
    });
    const data = await res.json();
    if (res.ok) {
      showToast('Perintah scan WiFi dikirim! Tunggu ~15 detik...', 'info');
      document.getElementById('wifi-list').innerHTML = `
        <div class="loading-placeholder">
          <div class="spinner"></div>
          <p>Menunggu hasil scan dari ${deviceId}...</p>
        </div>`;
      // Poll hasil setelah 15 detik
      setTimeout(() => loadWifiList(deviceId), 15000);
    } else {
      showToast(data.error || 'Gagal mengirim perintah.', 'error');
    }
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  } finally {
    btn.disabled = false;
    btn.innerHTML = '<span>📡</span> Scan WiFi';
  }
}

async function loadWifiList(deviceId) {
  try {
    const networks = await fetchWifiList(deviceId);
    renderWifiList(networks);
  } catch {
    showToast('Gagal memuat daftar WiFi.', 'error');
  }
}

function renderWifiList(networks) {
  const list  = document.getElementById('wifi-list');
  const badge = document.getElementById('wifi-count-badge');
  badge.textContent = networks.length > 0 ? `${networks.length} jaringan` : '-';

  if (!networks.length) {
    list.innerHTML = `<div class="wifi-empty"><span>📡</span><p>Tidak ada hasil scan. Coba scan ulang.</p></div>`;
    return;
  }

  list.innerHTML = networks.map(n => {
    const bars = getSignalBars(n.rssi);
    return `
    <div class="wifi-item" onclick="openWifiModal('${n.ssid.replace(/'/g,"\\'")}', ${n.encrypted})">
      <div class="wifi-item-left">
        <span class="wifi-signal">${bars}</span>
        <div>
          <div class="wifi-ssid">${n.ssid}</div>
          <div class="wifi-meta">${n.rssi} dBm · ${n.encrypted ? 'Terenkripsi' : 'Terbuka'}</div>
        </div>
      </div>
      <span class="wifi-lock">${n.encrypted ? '🔒' : '🔓'}</span>
    </div>`;
  }).join('');
}

function getSignalBars(rssi) {
  if (rssi >= -55) return '📶';
  if (rssi >= -70) return '🔵';
  if (rssi >= -80) return '🟡';
  return '🔴';
}

function openWifiModal(ssid, encrypted) {
  selectedSsid = ssid;
  document.getElementById('modal-ssid-title').textContent = `Sambungkan ke "${ssid}"`;
  document.getElementById('modal-ssid').value = ssid;
  document.getElementById('modal-password').value = '';
  document.getElementById('modal-password').placeholder = encrypted 
    ? 'Masukkan kata sandi...' 
    : 'Jaringan terbuka (kosongkan jika tidak ada password)';
  document.getElementById('wifi-modal').classList.add('open');
}

function closeWifiModal(event) {
  if (event && event.target !== document.getElementById('wifi-modal')) return;
  document.getElementById('wifi-modal').classList.remove('open');
}

function togglePassword() {
  const inp = document.getElementById('modal-password');
  inp.type = inp.type === 'password' ? 'text' : 'password';
}

async function connectToWifi() {
  const deviceId  = selectedWifiDevice;
  const ssid      = document.getElementById('modal-ssid').value;
  const password  = document.getElementById('modal-password').value;

  if (!deviceId) { showToast('Pilih perangkat terlebih dahulu.', 'error'); return; }

  const btn = document.getElementById('connect-btn');
  btn.disabled = true;
  btn.textContent = 'Menyambungkan...';

  try {
    const res = await fetch(`${API_BASE}/wifi-connect`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ device_id: deviceId, ssid, password })
    });
    const data = await res.json();
    if (res.ok) {
      document.getElementById('wifi-modal').classList.remove('open');
      showToast(`Perintah sambung ke "${ssid}" berhasil dikirim!`, 'success');
    } else {
      showToast(data.error || 'Gagal mengirim perintah.', 'error');
    }
  } catch (err) {
    showToast('Error: ' + err.message, 'error');
  } finally {
    btn.disabled = false;
    btn.textContent = 'Sambungkan';
  }
}

// ==========================================
// PAGE NAVIGATION
// ==========================================
function showPage(name) {
  document.querySelectorAll('.page').forEach(p => p.classList.remove('active'));
  document.querySelectorAll('.nav-item').forEach(n => n.classList.remove('active'));

  const page = document.getElementById(`page-${name}`);
  const nav  = document.getElementById(`nav-${name}`);
  if (page) page.classList.add('active');
  if (nav)  nav.classList.add('active');

  const titles = {
    dashboard: 'Dashboard',
    devices:   'Semua Perangkat',
    map:       'Peta GPS',
    wifi:      'WiFi Manager',
    history:   'Riwayat Event'
  };
  document.getElementById('page-title').textContent = titles[name] || 'Dashboard';

  // Inisialisasi khusus per halaman
  if (name === 'map') {
    initMap();
    setTimeout(() => { if (leafletMap) leafletMap.invalidateSize(); }, 300);
    updateMapMarkers(devicesData);
  }
  if (name === 'wifi') {
    populateWifiDeviceSelect();
  }

  // Auto close sidebar on mobile
  if (window.innerWidth <= 768) {
    document.getElementById('sidebar').classList.remove('mobile-open');
  }
}

function toggleSidebar() {
  const sidebar = document.getElementById('sidebar');
  if (window.innerWidth <= 768) {
    sidebar.classList.toggle('mobile-open');
  } else {
    sidebar.classList.toggle('collapsed');
  }
}

// ==========================================
// SIDEBAR UTILS
// ==========================================
function updateSidebar(devices) {
  const online = devices.filter(d => d.status === 'online').length;
  const badge  = document.getElementById('connection-badge');
  const dot    = badge.querySelector('.badge-dot');
  const text   = document.getElementById('connection-text');

  if (online > 0) {
    badge.style.color = 'var(--accent-green)';
    dot.style.background = 'var(--accent-green)';
    dot.style.boxShadow = '0 0 8px var(--accent-green)';
    text.textContent = `${online} Online`;
  } else {
    badge.style.color = 'var(--accent-red)';
    dot.style.background = 'var(--accent-red)';
    dot.style.boxShadow = '0 0 8px var(--accent-red)';
    text.textContent = 'Semua Offline';
  }
}

function updateLastUpdateTime() {
  const now = new Date();
  document.getElementById('last-update-text').textContent = 
    `Update: ${now.toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit', second: '2-digit' })}`;
}

// ==========================================
// UI UTILS
// ==========================================
function showRefreshSpin(show) {
  const btn = document.getElementById('refresh-btn');
  if (show) btn.classList.add('spinning');
  else btn.classList.remove('spinning');
}

let toastTimer;
function showToast(msg, type = 'info') {
  const toast = document.getElementById('toast');
  toast.textContent = msg;
  toast.className = `toast ${type} show`;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => toast.classList.remove('show'), 3500);
}

function formatTime(isoStr) {
  if (!isoStr) return 'N/A';
  try {
    const d = new Date(isoStr);
    const now = new Date();
    const diff = (now - d) / 1000;
    if (diff < 60)  return `${Math.round(diff)}s lalu`;
    if (diff < 3600) return `${Math.round(diff/60)}m lalu`;
    if (diff < 86400) return `${Math.round(diff/3600)}j lalu`;
    return d.toLocaleDateString('id-ID');
  } catch { return isoStr; }
}
