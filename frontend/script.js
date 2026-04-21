let STORE_DATA = [];
let ACCESS_TOKEN = "";
let USERNAME = "";

document.addEventListener('DOMContentLoaded', async () => {

    try {
        // cek apakah habis login Google
        const res = await fetch('http://localhost:5000/api/me', {
            credentials: 'include'
        });

        if (res.ok) {
            const data = await res.json();

            localStorage.setItem('enjambre_token', data.token);
            localStorage.setItem('isLoggedIn', 'true');
            localStorage.setItem('enjambre_user', data.username);

            ACCESS_TOKEN = data.token;
            USERNAME = data.username;

            showMainContent();
            return;
        }
    } catch (err) {
        console.log("Belum login Google");
    }

    // fallback login biasa
    const isLoggedIn = localStorage.getItem('isLoggedIn');
    ACCESS_TOKEN = localStorage.getItem('enjambre_token') || "";
    USERNAME = localStorage.getItem('enjambre_user') || "";

    if (isLoggedIn === 'true' && ACCESS_TOKEN) {
        showMainContent();
    } else {
        showLoginScreen();
    }

    updateCartBadge();
});

async function handleLogin() {
    const userVal = document.getElementById('username').value;
    const passVal = document.getElementById('password').value;

    if (!userVal || !passVal) return alert("Isi username dan password!");

    try {
        const response = await fetch('http://localhost:5000/api/login', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username: userVal, password: passVal })
        });

        if (response.ok) {
            const result = await response.json();
            
            localStorage.setItem('isLoggedIn', 'true');
            localStorage.setItem('enjambre_token', result.token);
            localStorage.setItem('enjambre_user', userVal);
            
            ACCESS_TOKEN = result.token;
            USERNAME = userVal;

            showMainContent();
        } else {
            alert("Login Gagal. Periksa kembali akun Anda.");
        }
    } catch (err) {
        console.error("Login Error:", err);
        alert("Server tidak merespon.");
    }
}

function handleLogout() {
    localStorage.removeItem('isLoggedIn');
    localStorage.removeItem('enjambre_token');
    localStorage.removeItem('enjambre_user');

    location.reload();
}

// --- UI ---
function showMainContent() {
    document.getElementById('login-screen').style.display = 'none';
    document.getElementById('main-content').style.display = 'block';
    document.getElementById('game-detail-screen').style.display = 'none';
    document.getElementById('user-name-display').innerText = USERNAME;
    
    fetchStoreItems();
}

function showLoginScreen() {
    document.getElementById('login-screen').style.display = 'flex';
    document.getElementById('main-content').style.display = 'none';
}

function goHome() {
    if (localStorage.getItem('isLoggedIn') === 'true') {
        closeDetail();
    } else {
        location.reload();
    }
}

// --- STORE ---
async function fetchStoreItems() {
    if (!ACCESS_TOKEN) return;

    try {
        const response = await fetch('http://localhost:5000/api/games', {
            method: 'GET',
            headers: { 'Authorization': `Bearer ${ACCESS_TOKEN}` }
        });

        STORE_DATA = await response.json();
        renderGames(STORE_DATA);
    } catch (err) {
        console.error("Fetch Error:", err);
    }
}

function renderGames(items) {
    const grid = document.getElementById('game-list');
    if (!grid) return;

    grid.innerHTML = "";

    items.forEach(game => {
        grid.innerHTML += `
            <div class="game-card" onclick="showGameDetail(${game.id})">
                <img src="${game.image}" class="card-cover">
                <div class="game-info">
                    <h3>${game.title}</h3>
                    <p class="price">Rp ${(game.price || 0).toLocaleString('id-ID')}</p>
                    <button onclick="event.stopPropagation(); handleAddToCart(${game.id})" class="btn-buy">Add to Cart</button>
                </div>
            </div>`;
    });
}

// --- CART ---
function handleAddToCart(gameId) {
    const game = STORE_DATA.find(g => g.id === gameId);
    if (!game) return;

    let cart = JSON.parse(localStorage.getItem('enjambre_cart')) || [];

    const isExist = cart.some(item => item.id === gameId);
    
    if (!isExist) {
        cart.push(game);
        localStorage.setItem('enjambre_cart', JSON.stringify(cart));
        updateCartBadge();
        showEpicNotification(game);
    } else {
        alert("Game sudah ada di keranjang!");
    }
}

function updateCartBadge() {
    const badge = document.getElementById('cart-count');
    if (!badge) return;

    const cart = JSON.parse(localStorage.getItem('enjambre_cart')) || [];
    badge.innerText = cart.length;
    badge.style.display = cart.length > 0 ? 'flex' : 'none';
}

function showEpicNotification(game) {
    const container = document.getElementById('notification-container');
    if (!container) return;

    const notif = document.createElement('div');
    notif.className = 'epic-notif';
    notif.innerHTML = `
        <img src="${game.image}" class="notif-img">
        <div>
            <h4>SUKSES!</h4>
            <p>${game.title} masuk keranjang.</p>
        </div>`;

    container.appendChild(notif);

    setTimeout(() => {
        notif.remove();
    }, 3000);
}

// --- DETAIL ---
function showGameDetail(id) {
    const game = STORE_DATA.find(g => g.id === id);
    if (!game) return;

    document.getElementById('main-content').style.display = 'none';
    document.getElementById('game-detail-screen').style.display = 'block';

    document.getElementById('detail-content').innerHTML = `
        <h1>${game.title}</h1>
        <p>Rp ${game.price.toLocaleString('id-ID')}</p>
        <button onclick="handleAddToCart(${game.id})">Add to Cart</button>
    `;
}

function closeDetail() {
    document.getElementById('game-detail-screen').style.display = 'none';
    document.getElementById('main-content').style.display = 'block';
}

// --- GOOGLE LOGIN ---
function loginWithGoogle() {
    window.location.href = "http://localhost:5000/auth/google";
}