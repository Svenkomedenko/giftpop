// ===== Pomoćne funkcije =====
const $ = (sel) => document.querySelector(sel);
const $$ = (sel) => Array.from(document.querySelectorAll(sel));

// ============================================================
//  PRIJEVODI / TRANSLATIONS  (tekst stranice na hrvatskom i engleskom)
// ============================================================
const I18N = {
  hr: {
    title: "GiftPop – božićni pokloni za djecu (demo)",
    metaDesc: "Demo web trgovina – božićni pokloni za djecu. Nije prava trgovina.",
    demoBar: "⚠️ DEMO – ovo je primjer stranice. Ne možeš ništa kupiti i nema pravog plaćanja.",
    logo: "Gift<b>Pop</b>",
    navHome: "Početna",
    navProducts: "Proizvodi",
    navAbout: "O nama",
    navContact: "Kontakt",
    cart: "Košarica",
    cartOpen: "Otvori košaricu",
    menu: "Izbornik",
    heroBadge: "🎄 Božićna ponuda · Pokloni koji oduševljavaju",
    heroTitle: "Najbolji pokloni za djecu ovog Božića 🎁",
    heroText: "Kreativni pokloni koje djeca obožavaju: grebanje duge, čarobno bojanje vodom i crtanje na LCD ploči. Pronađite <strong>najbolji poklon</strong> ispod bora! 🎄",
    heroBtn1: "Pogledaj poklone",
    heroBtn2: "🎬 Pogledaj video",
    perk1: "🚚 Brza dostava",
    perk2: "↩️ Povrat u 14 dana",
    perk3: "🔒 Sigurna kupnja",
    productsTitle: "🎁 Božićni pokloni",
    productsSub: "Tri kreativna poklona koja će razveseliti svako dijete.",
    exampleTag: "Primjer proizvoda",
    details: "Detalji",
    toCart: "Dodaj u košaricu",
    addToCart: "Dodaj u košaricu",
    aboutTitle: "O nama",
    aboutText: "GiftPop bira kreativne i zabavne poklone za djecu. Za ovaj Božić odabrali smo tri poklona koji potiču maštu: dugin papir za grebanje, čarobnu bojanku s vodom i LCD ploču za crtanje.",
    aboutPlaceholder: "(Ovdje upiši svoju priču – zašto si pokrenuo trgovinu i što želiš prodavati.)",
    aboutCard1Title: "Kreativno",
    aboutCard1Text: "Pokloni koji potiču dječju maštu.",
    aboutCard2Title: "Bez nereda",
    aboutCard2Text: "Bez boja, flomastera i papira.",
    aboutCard3Title: "Za svu djecu",
    aboutCard3Text: "Zabava za male i velike umjetnike.",
    contactTitle: "Kontakt",
    contactSub: "Imaš pitanje? Pošalji poruku (demo obrazac – poruka se ne šalje).",
    formName: "Ime",
    formNamePh: "Tvoje ime",
    formEmail: "E-mail",
    formEmailPh: "tvoj@email.hr",
    formMessage: "Poruka",
    formMessagePh: "Napiši poruku...",
    formSend: "Pošalji (demo)",
    formNote: "Hvala! Ovo je demo obrazac pa poruka nije poslana. 🙂",
    footerBrand: "🎁 GiftPop",
    footerAbout: "Demo web trgovina za učenje. Nije prava trgovina.",
    footerReturnsTitle: "Povrat i zamjena",
    footerReturns: "[Ovdje ide pravilo o povratu.] Prema pravilima EU-a, kupac online kupnje ima pravo vratiti proizvod u roku od 14 dana bez objašnjenja.",
    footerLinksTitle: "Poveznice",
    footerBottom: "© 2026 GiftPop · DEMO stranica – nema pravog plaćanja.",
    close: "Zatvori",
    cartTitle: "🛒 Tvoja košarica",
    cartClose: "Zatvori košaricu",
    cartDemoNote: "Demo košarica – nema pravog plaćanja.",
    cartEmpty: "Košarica je prazna. 🛒<br>Dodaj neki poklon!",
    remove: "Ukloni",
    less: "Manje",
    more: "Više",
    total: "Ukupno:",
    order: "Plaćanje",
    added: "✅ Dodano: ",
    checkoutEmpty: "Košarica je prazna.",
    checkoutBack: "← Natrag na košaricu",
    checkoutTitle: "Plaćanje",
    payCard: "Plati karticom (Stripe)",
    payPaypal: "PayPal",
    paySoon: "Plaćanje uskoro",
    stripeQtyNote: "Količinu možete prilagoditi na Stripeu ako poveznica to dopušta.",
    checkoutNote: "Plaćanja sigurno obrađuju Stripe i PayPal. Imate pravo na povrat u roku od 14 dana (EU).",
    navVideo: "Video",
    videoTitle: "🎬 Pogledaj video",
    videoSub: "Pogledajte kako naši pokloni izgledaju u akciji!",
    videoUnsupported: "Vaš preglednik ne podržava video.",
    locale: "hr-HR"
  },
  en: {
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
    paySoon: "Payment coming soon",
    stripeQtyNote: "You can adjust the quantity on Stripe if the link allows it.",
    checkoutNote: "Payments are processed securely by Stripe and PayPal. You have a 14-day right of return (EU).",
    navVideo: "Video",
    videoTitle: "🎬 Watch the video",
    videoSub: "See our gifts in action!",
    videoUnsupported: "Your browser does not support video.",
    locale: "en-IE"
  }
};

// ===== Jezik / Language (pamti se u pregledniku, zadano: hrvatski) =====
// Default language: English. Only a visitor who picked Croatian (saved demo_jezik = 'hr') gets Croatian.
let lang = "en";
try { const saved = localStorage.getItem("demo_jezik"); if (saved === "hr") lang = "hr"; } catch (e) {}

function t(key) { return I18N[lang][key] ?? I18N.en[key] ?? I18N.hr[key] ?? key; }

// Tekst proizvoda na odabranom jeziku (ako engleski nedostaje, koristi se hrvatski)
function pName(p) { return lang === "en" && p.nazivEn ? p.nazivEn : p.naziv; }
function pDesc(p) { return lang === "en" && p.opisEn ? p.opisEn : p.opis; }
function pFlag(p) { return lang === "en" && p.oznakaEn ? p.oznakaEn : p.oznaka; }
function pVideo(p) { return lang === "en" && p.videoEn ? p.videoEn : p.videoHr; }
function pPoster(p) { return lang === "en" && p.posterEn ? p.posterEn : p.posterHr; }

// ===== Video sekcija (video na jeziku stranice) =====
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
  document.documentElement.lang = lang;
  $$("[data-i18n]").forEach((el) => { el.textContent = t(el.dataset.i18n); });
  $$("[data-i18n-html]").forEach((el) => { el.innerHTML = t(el.dataset.i18nHtml); });
  $$("[data-i18n-placeholder]").forEach((el) => { el.placeholder = t(el.dataset.i18nPlaceholder); });
  $$("[data-i18n-aria]").forEach((el) => { el.setAttribute("aria-label", t(el.dataset.i18nAria)); });
  $$("[data-i18n-content]").forEach((el) => { el.setAttribute("content", t(el.dataset.i18nContent)); });
  $$(".lang-btn").forEach((b) => {
    const on = b.dataset.lang === lang;
    b.classList.toggle("active", on);
    b.setAttribute("aria-pressed", String(on));
  });
  renderProducts();
  renderVideos();
  renderCart();
  renderCheckout();
  syncPaymentChrome();
  if (modalId && !$("#modalOverlay").hidden) fillModal(modalId);
}

function setLanguage(l) {
  if (l !== "hr" && l !== "en") return;
  lang = l;
  try { localStorage.setItem("demo_jezik", lang); } catch (e) {}
  applyLanguage();
}

const formatEUR = (n) => n.toLocaleString(I18N[lang].locale, { style: "currency", currency: "EUR" });
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

// ===== Prikaz proizvoda =====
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

// ===== Košarica (demo, sprema se u preglednik) =====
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

// ===== Plaćanje / Checkout (Stripe Payment Links + PayPal.Me) =====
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

function paymentsConfig() {
  const raw = window.GIFTPOP_PAYMENTS || {};
  const stripeLinks = {};
  const src = raw.stripeLinks && typeof raw.stripeLinks === "object" ? raw.stripeLinks : {};
  Object.keys(src).forEach((id) => {
    const trimmed = typeof src[id] === "string" ? src[id].trim() : "";
    const url = httpsUrl(trimmed);
    if (url && /(^|\.)stripe\.com$/i.test(url.hostname)) stripeLinks[String(id)] = trimmed;
  });
  const paypalRaw = typeof raw.paypalMe === "string" ? raw.paypalMe.trim() : "";
  const paypal = httpsUrl(paypalRaw);
  const paypalMe = paypal && /^(www\.)?paypal\.me$/i.test(paypal.hostname)
    ? paypalRaw.replace(/\/+$/, "")
    : "";
  return { stripeLinks, paypalMe, any: Object.keys(stripeLinks).length > 0 || paypalMe !== "" };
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

  if (cfg.paypalMe && total > 0) {
    paypalEl.innerHTML = payLink("paypal", `${cfg.paypalMe}/${amountEUR(total)}EUR`, t("payPaypal"));
  } else {
    paypalEl.innerHTML = payCaption(t("payPaypal"), payDisabled("paypal"));
  }
}

// ===== Modal s detaljima =====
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

// ===== Toast poruka =====
let toastTimer;
function showToast(msg) {
  const tEl = $("#toast");
  tEl.textContent = msg;
  tEl.hidden = false;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => (tEl.hidden = true), 2200);
}

// ===== Događaji =====
document.addEventListener("click", (e) => {
  const el = e.target.closest("[data-detail],[data-add],[data-qty],[data-remove],[data-lang]");
  if (!el) return;
  if (el.dataset.lang) setLanguage(el.dataset.lang);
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
