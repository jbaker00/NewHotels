import { firebaseConfig } from "./config.js";
import { initializeApp } from "https://www.gstatic.com/firebasejs/10.14.0/firebase-app.js";
import {
  getAuth,
  signInWithPopup,
  signOut,
  GoogleAuthProvider,
  onAuthStateChanged,
} from "https://www.gstatic.com/firebasejs/10.14.0/firebase-auth.js";
import {
  getFirestore,
  collection,
  doc,
  getDoc,
  addDoc,
  setDoc,
  deleteDoc,
  onSnapshot,
  orderBy,
  query,
  Timestamp,
} from "https://www.gstatic.com/firebasejs/10.14.0/firebase-firestore.js";

const app = initializeApp(firebaseConfig);
const auth = getAuth(app);
const db = getFirestore(app);

// ── DOM refs ──────────────────────────────────────────────────────────────────
const authScreen      = document.getElementById("auth-screen");
const appScreen       = document.getElementById("app-screen");
const signInBtn       = document.getElementById("sign-in-btn");
const signOutBtn      = document.getElementById("sign-out-btn");
const authError       = document.getElementById("auth-error");
const addBtn          = document.getElementById("add-btn");
const itemList        = document.getElementById("item-list");
const modalOverlay    = document.getElementById("modal-overlay");
const modalTitle      = document.getElementById("modal-title");
const modalCloseBtn   = document.getElementById("modal-close-btn");
const itemForm        = document.getElementById("item-form");
const formDocId       = document.getElementById("form-doc-id");
const formName        = document.getElementById("form-name");
const formIsland      = document.getElementById("form-island");
const formCountry     = document.getElementById("form-country");
const formCity        = document.getElementById("form-city");
const formOpeningDate = document.getElementById("form-opening-date");
const formStars       = document.getElementById("form-stars");
const formBrand       = document.getElementById("form-brand");
const formRooms       = document.getElementById("form-rooms");
const formPrice       = document.getElementById("form-price");
const formCurrency    = document.getElementById("form-currency");
const formAmenities   = document.getElementById("form-amenities");
const formIsOpen      = document.getElementById("form-is-open");
const formImage       = document.getElementById("form-image");
const formWebsite     = document.getElementById("form-website");
const formDescription = document.getElementById("form-description");
const formError       = document.getElementById("form-error");
const formCancelBtn   = document.getElementById("form-cancel-btn");

// ── State ─────────────────────────────────────────────────────────────────────
let unsubscribe = null;

// ── Auth ──────────────────────────────────────────────────────────────────────
onAuthStateChanged(auth, async (user) => {
  if (user) {
    const allowed = await checkAdminAllowlist(user.email);
    if (allowed) {
      showApp();
      startListener();
    } else {
      showError(authError, `Access denied. ${user.email} is not an authorized admin.`);
      await signOut(auth);
    }
  } else {
    showAuth();
    stopListener();
  }
});

signInBtn.addEventListener("click", async () => {
  hideError(authError);
  const provider = new GoogleAuthProvider();
  try {
    await signInWithPopup(auth, provider);
  } catch (err) {
    showError(authError, err.message);
  }
});

signOutBtn.addEventListener("click", () => signOut(auth));

async function checkAdminAllowlist(email) {
  const ref = doc(db, "admins", email);
  const snap = await getDoc(ref);
  return snap.exists();
}

// ── Screen helpers ────────────────────────────────────────────────────────────
function showApp() {
  authScreen.classList.add("hidden");
  appScreen.classList.remove("hidden");
}

function showAuth() {
  appScreen.classList.add("hidden");
  authScreen.classList.remove("hidden");
}

// ── Firestore listener ────────────────────────────────────────────────────────
function startListener() {
  const q = query(collection(db, "new_hotels"), orderBy("openingDate", "desc"));
  unsubscribe = onSnapshot(q, (snapshot) => {
    renderItems(snapshot.docs.map((d) => ({ id: d.id, ...d.data() })));
  }, (err) => {
    console.error("Snapshot error:", err);
  });
}

function stopListener() {
  if (unsubscribe) { unsubscribe(); unsubscribe = null; }
}

// ── Helpers ───────────────────────────────────────────────────────────────────
function fmtDate(ts) {
  if (!ts) return "—";
  const d = ts.toDate ? ts.toDate() : new Date(ts);
  return d.toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" });
}

function tsToInputDate(ts) {
  if (!ts) return "";
  const d = ts.toDate ? ts.toDate() : new Date(ts);
  return d.toISOString().slice(0, 10);
}

function starsHtml(n) {
  const count = parseInt(n) || 0;
  return '<span class="stars">' + "★".repeat(count) + '<span class="stars-empty">' + "★".repeat(5 - count) + "</span></span>";
}

// ── Render ────────────────────────────────────────────────────────────────────
function renderItems(items) {
  if (items.length === 0) {
    itemList.innerHTML = `<div class="empty-state">No hotels yet. Click <strong>+ Add Hotel</strong> to get started.</div>`;
    return;
  }

  itemList.innerHTML = items.map((h) => {
    const openBadge = h.isOpen
      ? `<span class="badge badge-open">OPEN</span>`
      : `<span class="badge badge-soon">SOON</span>`;
    const amenityList = Array.isArray(h.amenities) && h.amenities.length
      ? h.amenities.slice(0, 3).map(a => `<span class="pill">${escHtml(a)}</span>`).join("") + (h.amenities.length > 3 ? `<span class="pill pill-more">+${h.amenities.length - 3}</span>` : "")
      : "";
    return `
    <div class="item-card">
      ${h.imageURL ? `<img class="item-img" src="${escHtml(h.imageURL)}" alt="${escHtml(h.name)}" onerror="this.style.display='none'" />` : ""}
      <div class="item-body">
        <div class="item-top-row">
          <h3>${escHtml(h.name)}</h3>
          ${openBadge}
        </div>
        <div class="stars-row">
          ${starsHtml(h.stars)}
          ${h.brand ? `<span class="brand-tag">${escHtml(h.brand)}</span>` : ""}
        </div>
        <p class="item-meta">📍 ${escHtml(h.island || "")}${h.island && h.city ? " · " : ""}${escHtml(h.city || "")}</p>
        <p class="item-meta">📅 Opens: ${fmtDate(h.openingDate)}</p>
        ${amenityList ? `<div class="pill-row">${amenityList}</div>` : ""}
        <div class="item-footer-row">
          <span class="price-tag">${h.currency || "USD"} ${h.pricePerNight != null ? Number(h.pricePerNight).toLocaleString() : "—"}<span class="price-unit">/night</span></span>
          ${h.rooms ? `<span class="rooms-tag">${h.rooms} rooms</span>` : ""}
        </div>
      </div>
      <div class="item-actions">
        <button class="btn btn-sm btn-ghost" onclick="editItem(${escHtml(JSON.stringify(h.id))})">Edit</button>
        <button class="btn btn-sm btn-danger" onclick="deleteItem(${escHtml(JSON.stringify(h.id))}, ${escHtml(JSON.stringify(h.name))})">Delete</button>
      </div>
    </div>`;
  }).join("");
}

function escHtml(str) {
  if (str == null) return "";
  return String(str)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;");
}

// ── Modal ─────────────────────────────────────────────────────────────────────
addBtn.addEventListener("click", () => openModal(null));
modalCloseBtn.addEventListener("click", closeModal);
formCancelBtn.addEventListener("click", closeModal);
modalOverlay.addEventListener("click", (e) => { if (e.target === modalOverlay) closeModal(); });

function openModal(item) {
  formDocId.value       = item?.id ?? "";
  formName.value        = item?.name ?? "";
  formIsland.value      = item?.island ?? "";
  formCountry.value     = item?.country ?? "";
  formCity.value        = item?.city ?? "";
  formOpeningDate.value = item?.openingDate ? tsToInputDate(item.openingDate) : "";
  formStars.value       = item?.stars ?? "";
  formBrand.value       = item?.brand ?? "";
  formRooms.value       = item?.rooms ?? "";
  formPrice.value       = item?.pricePerNight ?? "";
  formCurrency.value    = item?.currency ?? "USD";
  formAmenities.value   = Array.isArray(item?.amenities) ? item.amenities.join(", ") : (item?.amenities ?? "");
  formIsOpen.checked    = !!item?.isOpen;
  formImage.value       = item?.imageURL ?? "";
  formWebsite.value     = item?.websiteURL ?? "";
  formDescription.value = item?.description ?? "";
  modalTitle.textContent = item ? `Edit: ${item.name}` : "New Hotel";
  hideError(formError);
  modalOverlay.classList.remove("hidden");
  formName.focus();
}

function closeModal() {
  modalOverlay.classList.add("hidden");
  itemForm.reset();
}

// ── CRUD ──────────────────────────────────────────────────────────────────────
itemForm.addEventListener("submit", async (e) => {
  e.preventDefault();
  hideError(formError);

  const openingVal = formOpeningDate.value;
  const amenitiesRaw = formAmenities.value.trim();
  const amenitiesArr = amenitiesRaw
    ? amenitiesRaw.split(",").map(s => s.trim()).filter(Boolean)
    : [];

  const data = {
    name:          formName.value.trim(),
    island:        formIsland.value,
    country:       formCountry.value.trim(),
    city:          formCity.value.trim(),
    openingDate:   openingVal ? Timestamp.fromDate(new Date(openingVal + "T00:00:00")) : null,
    stars:         formStars.value ? Number(formStars.value) : null,
    brand:         formBrand.value.trim(),
    rooms:         formRooms.value !== "" ? Number(formRooms.value) : null,
    pricePerNight: formPrice.value !== "" ? Number(formPrice.value) : null,
    currency:      formCurrency.value,
    amenities:     amenitiesArr,
    isOpen:        formIsOpen.checked,
    imageURL:      formImage.value.trim(),
    websiteURL:    formWebsite.value.trim(),
    description:   formDescription.value.trim(),
  };

  try {
    const id = formDocId.value;
    if (id) {
      await setDoc(doc(db, "new_hotels", id), data);
    } else {
      await addDoc(collection(db, "new_hotels"), data);
    }
    closeModal();
  } catch (err) {
    showError(formError, err.message);
  }
});

window.editItem = async (id) => {
  const snap = await getDoc(doc(db, "new_hotels", id));
  if (snap.exists()) openModal({ id: snap.id, ...snap.data() });
};

window.deleteItem = async (id, name) => {
  if (!confirm(`Delete "${name}"? This cannot be undone.`)) return;
  try {
    await deleteDoc(doc(db, "new_hotels", id));
  } catch (err) {
    alert("Error deleting: " + err.message);
  }
};

// ── Error helpers ─────────────────────────────────────────────────────────────
function showError(el, msg) { el.textContent = msg; el.classList.remove("hidden"); }
function hideError(el)      { el.textContent = ""; el.classList.add("hidden"); }
