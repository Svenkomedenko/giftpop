// ===== Helper functions =====
const $ = (sel) => document.querySelector(sel);
const $$ = (sel) => Array.from(document.querySelectorAll(sel));

// ============================================================
//  TEXT (English only)
// ============================================================
const I18N = {
  title: "GiftPop – Christmas gifts for kids (demo)",
  metaDesc: "Demo web shop – Christmas gifts for kids. Not a real shop.",
  demoBar: "⚠️ DEMO – this is an example page. You can't buy anything and there is no real payment.",
  logo: "Gift<b>Pop</b>",
  navHome: "Home",
  navProducts: "Products",
  navAbout: "About us",
  navContact: "Contact",
  cart: "Cart",
  cartOpen: "Open cart",
  menu: "Menu",
  heroBadge: "🎄 Christmas picks · Gifts kids will love",
  heroTitle: "The best gifts for kids this Christmas 🎁",
  heroText: "Creative gifts kids love: rainbow scratch art, magic water painting and drawing on an LCD tablet. Find the <strong>best gift</strong> under the tree! 🎄",
  heroBtn1: "See the gifts",
  heroBtn2: "🎬 Watch video",
  perk1: "🚚 Fast delivery",
  perk2: "↩️ 14-day returns",
  perk3: "🔒 Secure shopping",
  productsTitle: "🎁 Christmas gifts",
  productsSub: "Three creative gifts that will make any child smile.",
  exampleTag: "Example product",
  details: "Details",
  toCart: "Add to cart",
  addToCart: "Add to cart",
  aboutTitle: "About us",
  aboutText: "GiftPop picks creative and fun gifts for kids. This Christmas we chose three gifts that spark imagination: rainbow scratch art paper, a magic water drawing book and an LCD writing tablet.",
  aboutPlaceholder: "(Write your story here – why you started the shop and what you want to sell.)",
  aboutCard1Title: "Creative",
  aboutCard1Text: "Gifts that spark kids' imagination.",
  aboutCard2Title: "No mess",
  aboutCard2Text: "No paint, markers or paper.",
  aboutCard3Title: "For all kids",
  aboutCard3Text: "Fun for little and big artists.",
  contactTitle: "Contact",
  contactSub: "Have a question? Send a message (demo form – the message is not sent).",
  formName: "Name",
  formNamePh: "Your name",
  formEmail: "E-mail",
  formEmailPh: "your@email.com",
  formMessage: "Message",
  formMessagePh: "Write your message...",
  formSend: "Send (demo)",
  formNote: "Thanks! This is a demo form, so the message was not sent. 🙂",
  footerBrand: "🎁 GiftPop",
  footerAbout: "A demo web shop for learning. Not a real shop.",
  footerReturnsTitle: "Returns and exchanges",
  footerReturns: "[Your return policy goes here.] Under EU rules, online shoppers have the right to return a product within 14 days without giving a reason.",
  footerLinksTitle: "Links",
  footerBottom: "© 2026 GiftPop · DEMO page – no real payment.",
  close: "Close",
  cartTitle: "🛒 Your cart",
  cartClose: "Close cart",
  cartDemoNote: "Demo cart – no real payment.",
  cartEmpty: "Your cart is empty. 🛒<br>Add a gift!",
  remove: "Remove",
  less: "Decrease quantity",
  more: "Increase quantity",
  total: "Total:",
  order: "Checkout",
  added: "✅ Added: ",
  checkoutEmpty: "Your cart is empty.",
  checkoutBack: "← Back to cart",
  checkoutTitle: "Checkout",
  payCard: "Pay by card (Stripe)",
  payPaypal: "PayPal",
  payPaypalCard: "Pay with PayPal or card",
  paySoon: "Payment coming soon",
  stripeQtyNote: "You can adjust the quantity on Stripe if the link allows it.",
  checkoutNote: "Payments are processed securely by Stripe and PayPal. You have a 14-day right of return (EU).",
  navVideo: "Video",
  videoTitle: "🎬 Watch the video",
  videoSub: "See our gifts in action!",
  videoUnsupported: "Your browser does not support video.",
  locale: "en-IE"
};

// ===== English-only text (any saved demo_jezik value is ignored) =====
function t(key) { return I18N[key] ?? key; }

// English product text; English videos and posters only
function pName(p) { return p.naziv; }
function pDesc(p) { return p.opis; }
function pFlag(p) { return p.oznaka; }
function pVideo(p) { return p.video; }
function pPoster(p) { return p.poster; }

// ===== Video section (English videos) =====
function renderVideos() {
  const box = $("#videoGrid");
  if (!box) return;
  box.innerHTML = PRODUCTS.filter((p) => pVideo(p)).map((p) => `
    <figure class="video-card">
      <video controls playsinline preload="none" poster="${esc(pPoster(p) || p.slika)}">
        <source src="${esc(pVideo(p))}" type="video/mp4" />
        ${esc(t("videoUnsupported"))}
      </video>
      <figcaption>
        <span>${esc(pName(p))}</span>
        <strong>${formatEUR(p.cijena)}</strong>
      </figcaption>
    </figure>`).join("");
}

function applyLanguage() {
  document.documentElement.lang = "en";
  $$("[data-i18n]").forEach((el) => { el.textContent = t(el.dataset.i18n); });
  $$("[data-i18n-html]").forEach((el) => { el.innerHTML = t(el.dataset.i18nHtml); });
  $$("[data-i18n-placeholder]").forEach((el) => { el.placeholder = t(el.dataset.i18nPlaceholder); });
  $$("[data-i18n-aria]").forEach((el) => { el.setAttribute("aria-label", t(el.dataset.i18nAria)); });
  $$("[data-i18n-content]").forEach((el) => { el.setAttribute("content", t(el.dataset.i18nContent)); });
  renderProducts();
  renderVideos();
  renderCart();
  renderCheckout();
  syncPaymentChrome();
  if (modalId && !$("#modalOverlay").hidden) fillModal(modalId);
}

const formatEUR = (n) => n.toLocaleString(I18N.locale, { style: "currency", currency: "EUR" });
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "\u0026amp;", "<": "\u0026lt;", ">": "\u0026gt;", '"': "\u0026quot;", "'": "\u0026#39;" }[c]));

// ===== Product display =====
function priceHTML(p) {
  return `${formatEUR(p.cijena)}${p.staraCijena ? `<span class="old">${formatEUR(p.staraCijena)}</span>` : ""}`;
}

function renderProducts() {
  const grid = $("#productGrid");
  grid.innerHTML = PRODUCTS.map((p) => {
    const name = esc(pName(p));
    const flag = pFlag(p);
    return `
    <article class="card">
      <div class="card-img" data-detail="${p.id}">
        ${flag ? `<span class="flag">🎁 ${esc(flag)}</span>` : ""}
        <img src="${esc(p.slika)}" alt="${name}" loading="lazy" />
      </div>
      <div class="card-body">
        <h3 data-detail="${p.id}">${name}</h3>
        <p class="card-desc">${esc(pDesc(p))}</p>
        <div class="price">${priceHTML(p)}</div>
        <div class="card-actions">
          <button class="btn btn-outline btn-small" data-detail="${p.id}">${esc(t("details"))}</button>
          <button class="btn btn-primary btn-small" data-add="${p.id}">${esc(t("toCart"))}</button>
        </div>
      </div>
    </article>`;
  }).join("");
}

// ===== Cart (saved in the browser) =====
let cart = [];
try { cart = JSON.parse(localStorage.getItem("demo_kosarica") || "[]"); } catch (e) { cart = []; }

function saveCart() {
  try { localStorage.setItem("demo_kosarica", JSON.stringify(cart)); } catch (e) {}
}

function addToCart(id) {
  const item = cart.find((c) => c.id === id);
  if (item) item.qty += 1;
  else cart.push({ id, qty: 1 });
  saveCart();
  renderCart();
  const p = PRODUCTS.find((x) => x.id === id);
  showToast(t("added") + (p ? pName(p) : ""));
}

function changeQty(id, d) {
  const item = cart.find((c) => c.id === id);
  if (!item) return;
  item.qty += d;
  if (item.qty <= 0) cart = cart.filter((c) => c.id !== id);
  saveCart();
  renderCart();
}

function renderCart() {
  const box = $("#cartItems");
  let total = 0, count = 0;
  const rows = cart.map((c) => {
    const p = PRODUCTS.find((x) => x.id === c.id);
    if (!p) return "";
    total += p.cijena * c.qty;
    count += c.qty;
    return `
      <div class="cart-item">
        <img src="${esc(p.slika)}" alt="" />
        <div>
          <h4>${esc(pName(p))}</h4>
          <div class="price">${formatEUR(p.cijena)}</div>
          <div class="qty">
            <button data-qty="${p.id}" data-d="-1" aria-label="${esc(t("less"))}">−</button>
            <span>${c.qty}</span>
            <button data-qty="${p.id}" data-d="1" aria-label="${esc(t("more"))}">+</button>
          </div>
        </div>
        <button class="remove" data-remove="${p.id}">${esc(t("remove"))}</button>
      </div>`;
  });
  box.innerHTML = count ? rows.join("") : `<p class="empty">${t("cartEmpty")}</p>`;
  $("#cartTotal").textContent = formatEUR(total);
  $("#cartCount").textContent = count;
  const checkoutView = $("#checkoutView");
  if (checkoutView && !checkoutView.hidden) {
    if (!cartLines().length) showCartView();
    else renderCheckout();
  }
}

function openCart() { $("#cartDrawer").classList.add("open"); $("#drawerOverlay").hidden = false; }
function closeCart() {
  $("#cartDrawer").classList.remove("open");
  $("#drawerOverlay").hidden = true;
  showCartView();
}
function showCartView() {
  const cartView = $("#cartView");
  const checkoutView = $("#checkoutView");
  if (cartView) cartView.hidden = false;
  if (checkoutView) checkoutView.hidden = true;
}

// ===== Checkout (Stripe Payment Links + PayPal.Me) =====
// No card fields live on this page. Buttons only open Stripe or PayPal.
function httpsUrl(value) {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  if (!trimmed) return null;
  let url;
  try { url = new URL(trimmed); } catch (e) { return null; }
  if (url.protocol !== "https:" || url.username || url.password) return null;
  return url;
}

function readLinkMap(src, hostPattern) {
  const links = {};
  if (!src || typeof src !== "object") return links;
  Object.keys(src).forEach((id) => {
    const trimmed = typeof src[id] === "string" ? src[id].trim() : "";
    const url = httpsUrl(trimmed);
    if (url && hostPattern.test(url.hostname)) links[String(id)] = trimmed;
  });
  return links;
}

function paymentsConfig() {
  const raw = window.GIFTPOP_PAYMENTS || {};
  const stripeLinks = readLinkMap(raw.stripeLinks, /(^|\.)stripe\.com$/i);
  // PayPal Business payment links (www.paypal.com or paypal.com)
  const paypalLinks = readLinkMap(raw.paypalLinks, /^(www\.)?paypal\.com$/i);
  const paypalRaw = typeof raw.paypalMe === "string" ? raw.paypalMe.trim() : "";
  const paypal = httpsUrl(paypalRaw);
  const paypalMe = paypal && /^(www\.)?paypal\.me$/i.test(paypal.hostname)
    ? paypalRaw.replace(/\/+$/, "")
    : "";
  const any = Object.keys(stripeLinks).length > 0 || Object.keys(paypalLinks).length > 0 || paypalMe !== "";
  return { stripeLinks, paypalLinks, paypalMe, any };
}

function syncPaymentChrome() {
  const configured = paymentsConfig().any;
  const bar = $("#demoBar");
  const note = $("#cartDemoNote");
  if (bar) bar.hidden = configured;
  if (note) note.hidden = configured;
  const height = bar && !bar.hidden ? bar.offsetHeight : 0;
  const visible = Math.max(0, height - window.scrollY);
  document.documentElement.style.setProperty("--demo-bar-h", visible + "px");
}

function cartLines() {
  return cart.map((c) => {
    const product = PRODUCTS.find((x) => x.id === c.id);
    if (!product || c.qty <= 0) return null;
    return { id: product.id, qty: c.qty, product, lineTotal: product.cijena * c.qty };
  }).filter(Boolean);
}

function cartSum(lines) {
  return Math.round(lines.reduce((sum, line) => sum + line.lineTotal, 0) * 100) / 100;
}

function amountEUR(n) {
  return (Math.round(n * 100) / 100).toFixed(2);
}

function payLink(kind, href, label, productId) {
  const product = productId ? ` data-product="${productId}"` : "";
  return `<a class="btn btn-primary full pay-link" data-pay="${kind}"${product} href="${esc(href)}" target="_blank" rel="noopener noreferrer">${esc(label)}</a>`;
}

function payDisabled(kind, productId) {
  const product = productId ? ` data-product="${productId}"` : "";
  return `<button type="button" class="btn btn-primary full" data-pay="${kind}"${product} disabled>${esc(t("paySoon"))}</button>`;
}

function payCaption(label, control) {
  return `<p class="pay-method">${esc(label)}</p>${control}`;
}

function renderCheckout() {
  const linesEl = $("#checkoutLines");
  const totalEl = $("#checkoutTotal");
  const stripeEl = $("#stripeSection");
  const paypalEl = $("#paypalSection");
  if (!linesEl || !totalEl || !stripeEl || !paypalEl) return;

  const cfg = paymentsConfig();
  const lines = cartLines();
  const total = cartSum(lines);
  linesEl.innerHTML = lines.map((line) =>
    `<li><span>${esc(pName(line.product))} × ${line.qty}</span><strong>${formatEUR(line.lineTotal)}</strong></li>`
  ).join("");
  totalEl.textContent = formatEUR(total);

  const stripeConfigured = Object.keys(cfg.stripeLinks).length > 0;
  const linkFor = (line) => cfg.stripeLinks[String(line.id)] || "";
  if (!stripeConfigured || !lines.length) {
    stripeEl.innerHTML = payCaption(t("payCard"), payDisabled("stripe"));
  } else if (lines.length === 1) {
    const url = linkFor(lines[0]);
    stripeEl.innerHTML = url
      ? payLink("stripe", url, t("payCard"), lines[0].id) + `<p class="qty-note">${esc(t("stripeQtyNote"))}</p>`
      : payCaption(t("payCard"), payDisabled("stripe"));
  } else {
    const anyLink = lines.some((line) => linkFor(line));
    const rows = lines.map((line) => {
      const url = linkFor(line);
      const button = url
        ? payLink("stripe", url, t("payCard"), line.id)
        : payDisabled("stripe", line.id);
      return `<div class="pay-row"><div class="pay-row-title"><span>${esc(pName(line.product))} × ${line.qty}</span><strong>${formatEUR(line.lineTotal)}</strong></div>${button}</div>`;
    }).join("");
    stripeEl.innerHTML = `<p class="pay-method">${esc(t("payCard"))}</p>${anyLink ? `<p class="qty-note">${esc(t("stripeQtyNote"))}</p>` : ""}${rows}`;
  }

  // PayPal Business link for each product line; the paypal.me button is only a
  // fallback for lines whose product has no PayPal Business link.
  const paypalButtons = [];
  const fallbackLines = [];
  lines.forEach((line) => {
    const url = cfg.paypalLinks[String(line.id)] || "";
    if (url) {
      const qtyNote = ` (qty ${line.qty} – choose ${line.qty} on PayPal)`;
      paypalButtons.push(payLink("paypal-business", url, `${t("payPaypalCard")} – ${pName(line.product)}${qtyNote}`, line.id));
    } else {
      fallbackLines.push(line);
    }
  });
  if (fallbackLines.length) {
    const fallbackTotal = cartSum(fallbackLines);
    if (cfg.paypalMe && fallbackTotal > 0) {
      const names = fallbackLines.map((line) => pName(line.product)).join(", ");
      paypalButtons.push(payLink("paypal", `${cfg.paypalMe}/${amountEUR(fallbackTotal)}EUR`, `${t("payPaypal")} – ${names}`));
    } else if (!paypalButtons.length) {
      paypalButtons.push(payCaption(t("payPaypal"), payDisabled("paypal")));
    }
  }
  paypalEl.innerHTML = paypalButtons.join("");
}

// ===== Product details modal =====
let modalId = null;
function fillModal(id) {
  const p = PRODUCTS.find((x) => x.id === id);
  if (!p) return;
  $("#modalImg").src = p.slika;
  $("#modalImg").alt = pName(p);
  $("#modalTitle").textContent = pName(p);
  $("#modalDesc").textContent = pDesc(p);
  $("#modalPrice").innerHTML = priceHTML(p);
  const flagEl = $("#modalFlag");
  if (flagEl) { flagEl.textContent = pFlag(p) ? "🎁 " + pFlag(p) : ""; flagEl.hidden = !pFlag(p); }
}
function openModal(id) {
  modalId = id;
  fillModal(id);
  $("#modalOverlay").hidden = false;
}
function closeModal() { $("#modalOverlay").hidden = true; }

// ===== Toast message =====
let toastTimer;
function showToast(msg) {
  const tEl = $("#toast");
  tEl.textContent = msg;
  tEl.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => (tEl.hidden = true), 2200);
}

// ===== Events =====
document.addEventListener("click", (e) => {
  const el = e.target.closest("[data-detail],[data-add],[data-qty],[data-remove]");
  if (!el) return;
  if (el.dataset.detail) openModal(Number(el.dataset.detail));
  if (el.dataset.add) addToCart(Number(el.dataset.add));
  if (el.dataset.qty) changeQty(Number(el.dataset.qty), Number(el.dataset.d));
  if (el.dataset.remove) { cart = cart.filter((c) => c.id !== Number(el.dataset.remove)); saveCart(); renderCart(); }
});

$("#cartBtn").addEventListener("click", openCart);
$("#cartClose").addEventListener("click", closeCart);
$("#drawerOverlay").addEventListener("click", closeCart);
$("#modalClose").addEventListener("click", closeModal);
$("#modalOverlay").addEventListener("click", (e) => { if (e.target.id === "modalOverlay") closeModal(); });
$("#modalAdd").addEventListener("click", () => { if (modalId) addToCart(modalId); closeModal(); });
document.addEventListener("keydown", (e) => { if (e.key === "Escape") { closeModal(); closeCart(); } });

$("#checkoutBtn").addEventListener("click", () => {
  if (!cartLines().length) {
    showToast(t("checkoutEmpty"));
    return;
  }
  renderCheckout();
  $("#cartView").hidden = true;
  $("#checkoutView").hidden = false;
});
$("#checkoutBack").addEventListener("click", showCartView);

window.addEventListener("resize", syncPaymentChrome);
window.addEventListener("scroll", syncPaymentChrome, { passive: true });

$("#menuToggle").addEventListener("click", () => $("#menu").classList.toggle("open"));
$("#menu").addEventListener("click", () => $("#menu").classList.remove("open"));

$("#contactForm").addEventListener("submit", (e) => {
  e.preventDefault();
  $("#contactNote").hidden = false;
});

// ===== Start =====
applyLanguage();
