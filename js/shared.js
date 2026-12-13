// ETO Express — shared code: Supabase client, cart, layout, helpers.
// Menu, ordering and payment systems connect here later (see MENU_DATA source below).

import { createClient } from 'https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/+esm';

const SUPABASE_URL = 'https://0ec90b57d6e95fcbda19832f.supabase.co';
const SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJib2x0IiwicmVmIjoiMGVjOTBiNTdkNmU5NWZjYmRhMTk4MzJmIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTg4ODE1NzQsImV4cCI6MTc1ODg4MTU3NH0.9I8-U0x86Ak8t2DGaIk0HfvTSLsAyzdnz-Nw00mMkKw';

export const supabase = createClient(SUPABASE_URL, SUPABASE_ANON_KEY);

/* ---------- formatting ---------- */
export function formatUsd(v) {
  return `$${Number(v).toFixed(2)}`;
}
export function formatZwg(v) {
  return `ZWG ${Number(v).toLocaleString('en-ZW', { minimumFractionDigits: 2, maximumFractionDigits: 2 })}`;
}
export function escapeHtml(s) {
  return String(s ?? '').replace(/[&<>"']/g, (c) => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
  }[c]));
}

/* ---------- toast ---------- */
let toastTimer = null;
export function showToast(message, isError = false) {
  let el = document.querySelector('.toast');
  if (!el) {
    el = document.createElement('div');
    el.className = 'toast';
    document.body.appendChild(el);
  }
  el.textContent = message;
  el.classList.toggle('error', isError);
  requestAnimationFrame(() => el.classList.add('show'));
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => el.classList.remove('show'), 2600);
}

/* ---------- cart (saved in this browser) ---------- */
const CART_KEY = 'eto-express-cart-v1';

export function getCart() {
  try {
    return JSON.parse(localStorage.getItem(CART_KEY)) || [];
  } catch {
    return [];
  }
}

function saveCart(items) {
  localStorage.setItem(CART_KEY, JSON.stringify(items));
  updateCartBadge();
  document.dispatchEvent(new CustomEvent('cart:changed'));
}

export function addToCart(item) {
  const items = getCart();
  const existing = items.find((i) => i.id === item.id);
  if (existing) {
    existing.qty += 1;
  } else {
    items.push({
      id: item.id,
      name: item.name,
      price_usd: Number(item.price_usd),
      price_zwg: Number(item.price_zwg ?? item.price_usd * 26),
      image_url: item.image_url || '',
      seller_name: item.seller_name || item.sellers?.name || '',
      qty: 1,
    });
  }
  saveCart(items);
  showToast(`${item.name} added to cart`);
}

export function setQty(id, qty) {
  let items = getCart();
  if (qty <= 0) {
    items = items.filter((i) => i.id !== id);
  } else {
    const it = items.find((i) => i.id === id);
    if (it) it.qty = qty;
  }
  saveCart(items);
}

export function removeFromCart(id) {
  setQty(id, 0);
}

export function clearCart() {
  saveCart([]);
}

export function cartTotals() {
  const items = getCart();
  const total_usd = items.reduce((s, i) => s + i.price_usd * i.qty, 0);
  const total_zwg = items.reduce((s, i) => s + i.price_zwg * i.qty, 0);
  return { items, total_usd, total_zwg, count: items.reduce((s, i) => s + i.qty, 0) };
}

export function updateCartBadge() {
  const { count } = cartTotals();
  document.querySelectorAll('[data-cart-count]').forEach((el) => {
    el.textContent = count;
    el.style.display = count > 0 ? 'inline-flex' : 'none';
  });
}

/* ---------- header / footer ---------- */
export function renderHeader(activePage) {
  const links = [
    ['/', 'Home', 'index.html'],
    ['/menu', 'Menu', 'menu.html'],
    ['/restaurants', 'Restaurants', 'restaurants.html'],
    ['/contact', 'Contact', 'contact.html'],
  ];
  const navLinks = links
    .map(([href, label, file]) =>
      `<a href="${file}" ${activePage === href ? 'aria-current="page"' : ''}>${label}</a>`)
    .join('');

  document.body.insertAdjacentHTML('afterbegin', `
    <header class="site-header">
      <div class="container nav-bar">
        <a class="brand" href="index.html" aria-label="ETO Express home">
          <svg width="40" height="40" viewBox="0 0 48 48" role="img" aria-label="Et logo">
            <rect x="1" y="1" width="46" height="46" rx="12" fill="#14532d"/>
            <text x="24" y="31" text-anchor="middle" font-family="Poppins, sans-serif" font-weight="700" font-size="19" fill="#fff">E<tspan fill="#f97316">t</tspan></text>
          </svg>
          <span class="brand-name">ETO <span>Express</span></span>
        </a>
        <nav class="main-nav" id="main-nav">${navLinks}</nav>
        <div class="nav-actions">
          <button class="cart-btn" id="open-cart" aria-label="Open cart">
            <svg width="17" height="17" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="21" r="1.6"/><circle cx="19" cy="21" r="1.6"/><path d="M2.5 3h2l2.6 12.4a2 2 0 0 0 2 1.6h8.6a2 2 0 0 0 2-1.6L21.5 7H6"/></svg>
            Cart <span class="cart-count" data-cart-count>0</span>
          </button>
          <button class="nav-toggle" id="nav-toggle" aria-label="Menu" aria-expanded="false">☰</button>
        </div>
      </div>
    </header>

    <div class="drawer-backdrop" id="drawer-backdrop"></div>
    <aside class="cart-drawer" id="cart-drawer" aria-label="Shopping cart">
      <div class="cart-drawer-head">
        <h2>Your cart</h2>
        <button class="icon-btn" id="close-cart" aria-label="Close cart">✕</button>
      </div>
      <div class="cart-items" id="cart-items"></div>
      <div class="cart-foot" id="cart-foot"></div>
    </aside>
  `);

  document.body.insertAdjacentHTML('beforeend', `
    <footer class="site-footer">
      <div class="container footer-inner">
        <div>
          <h4>ETO Express</h4>
          <p>Your food. Your neighbourhood. Delivered.</p>
          <p>Serving Kwekwe, Zimbabwe.</p>
        </div>
        <div>
          <h4>Explore</h4>
          <a href="index.html">Home</a>
          <a href="menu.html">Menu</a>
          <a href="restaurants.html">Restaurants</a>
          <a href="contact.html">Contact</a>
          <a href="admin.html">Owner login</a>
        </div>
        <div>
          <h4>Support</h4>
          <a href="https://wa.me/263790791582" target="_blank" rel="noopener">WhatsApp 079 079 1582</a>
          <a href="contact.html">Contact page</a>
        </div>
      </div>
      <div class="container footer-base">
        <span>© ${new Date().getFullYear()} ETO Express. All rights reserved.</span>
        <span class="built-by">Built by Princeeto</span>
      </div>
    </footer>
  `);

  setupCartDrawer();
  updateCartBadge();

  const toggle = document.getElementById('nav-toggle');
  const nav = document.getElementById('main-nav');
  toggle.addEventListener('click', () => {
    const open = nav.classList.toggle('open');
    toggle.setAttribute('aria-expanded', String(open));
  });
}

function setupCartDrawer() {
  const drawer = document.getElementById('cart-drawer');
  const backdrop = document.getElementById('drawer-backdrop');

  const open = () => { renderCartDrawer(); drawer.classList.add('open'); backdrop.classList.add('open'); };
  const close = () => { drawer.classList.remove('open'); backdrop.classList.remove('open'); };

  document.getElementById('open-cart').addEventListener('click', open);
  document.getElementById('close-cart').addEventListener('click', close);
  backdrop.addEventListener('click', close);
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); });
  document.addEventListener('cart:changed', () => {
    if (drawer.classList.contains('open')) renderCartDrawer();
  });
}

function renderCartDrawer() {
  const { items, total_usd, total_zwg, count } = cartTotals();
  const listEl = document.getElementById('cart-items');
  const footEl = document.getElementById('cart-foot');

  if (items.length === 0) {
    listEl.innerHTML = `<div class="cart-empty"><p>Your cart is empty.</p><p>Browse the menu and add something tasty.</p></div>`;
    footEl.innerHTML = `<a class="btn btn-primary" href="menu.html" style="width:100%">Browse menu</a>`;
    return;
  }

  listEl.innerHTML = items.map((i) => `
    <div class="cart-line">
      <img class="cart-thumb" src="${escapeHtml(i.image_url)}" alt="" onerror="this.style.visibility='hidden'"/>
      <div class="cart-line-info">
        <h4>${escapeHtml(i.name)}</h4>
        <span class="line-price">${formatUsd(i.price_usd)} · ${formatZwg(i.price_zwg)} each</span>
        <div class="qty-controls">
          <button class="qty-btn" data-dec="${i.id}" aria-label="Decrease quantity">−</button>
          <span>${i.qty}</span>
          <button class="qty-btn" data-inc="${i.id}" aria-label="Increase quantity">+</button>
          <button class="icon-btn" data-remove="${i.id}" aria-label="Remove ${escapeHtml(i.name)}" title="Remove">🗑</button>
        </div>
      </div>
    </div>
  `).join('');

  footEl.innerHTML = `
    <div class="cart-total-row">
      <span>Total (${count} item${count === 1 ? '' : 's'})</span>
      <span>${formatUsd(total_usd)}<small>${formatZwg(total_zwg)}</small></span>
    </div>
    <a class="btn btn-primary" href="checkout.html" style="width:100%">Go to checkout</a>
  `;

  listEl.querySelectorAll('[data-inc]').forEach((b) =>
    b.addEventListener('click', () => {
      const it = getCart().find((x) => x.id === b.dataset.inc);
      setQty(b.dataset.inc, it.qty + 1);
    }));
  listEl.querySelectorAll('[data-dec]').forEach((b) =>
    b.addEventListener('click', () => {
      const it = getCart().find((x) => x.id === b.dataset.dec);
      setQty(b.dataset.dec, it.qty - 1);
    }));
  listEl.querySelectorAll('[data-remove]').forEach((b) =>
    b.addEventListener('click', () => {
      removeFromCart(b.dataset.remove);
      showToast('Removed from cart');
    }));
}

/* ---------- data loading ---------- */
export async function fetchMenuData() {
  const [catsRes, itemsRes] = await Promise.all([
    supabase.from('categories').select('*').order('sort_order'),
    supabase.from('menu_items').select('*, sellers(name), categories(slug, name)').eq('is_available', true).order('sort_order'),
  ]);
  if (catsRes.error) throw catsRes.error;
  if (itemsRes.error) throw itemsRes.error;
  return { categories: catsRes.data || [], items: itemsRes.data || [] };
}

export async function fetchSellers() {
  const res = await supabase.from('sellers').select('*').eq('is_active', true).order('created_at');
  if (res.error) throw res.error;
  return res.data || [];
}

export async function fetchConfig() {
  const res = await supabase
    .from('app_config')
    .select('id, usd_to_zwg_rate, whatsapp_number, tagline, updated_at')
    .eq('id', 1)
    .maybeSingle();
  if (res.error) throw res.error;
  return res.data || { usd_to_zwg_rate: 26, whatsapp_number: '0790791582', tagline: 'Your food. Your neighbourhood. Delivered.' };
}
