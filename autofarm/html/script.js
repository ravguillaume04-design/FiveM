'use strict';

const menu       = document.getElementById('menu');
const statusDot  = document.getElementById('statusDot');
const statusLabel= document.getElementById('statusLabel');
const toggleBtn  = document.getElementById('toggleBtn');
const phaseValue = document.getElementById('phaseValue');
const phaseIcon  = document.getElementById('phaseIcon');
const statBle    = document.getElementById('statBle');
const statDonuts = document.getElementById('statDonuts');
const statCycles = document.getElementById('statCycles');
const progressFill = document.getElementById('progressFill');
const progressPct  = document.getElementById('progressPct');

const sliderQty      = document.getElementById('sliderQty');
const sliderQtyVal   = document.getElementById('sliderQtyVal');
const sliderCooldown = document.getElementById('sliderCooldown');
const sliderCooldownVal = document.getElementById('sliderCooldownVal');

// ── NUI callback helper ──────────────────────────────────────────────────────
function sendCallback(name, data = {}) {
  fetch(`https://autofarm/${name}`, {
    method:  'POST',
    headers: { 'Content-Type': 'application/json' },
    body:    JSON.stringify(data),
  }).catch(() => {});
}

// ── Affichage / masquage ─────────────────────────────────────────────────────
function showMenu() { menu.classList.remove('hidden'); }
function hideMenu() {
  menu.classList.add('hidden');
  sendCallback('close');
}

// ── Phase → label + icône ────────────────────────────────────────────────────
const PHASE_ICONS = {
  idle:          '○',
  waiting:       '◌',
  goto_vehicle:  '▶',
  open_trunk:    '□',
  harvest:       '◆',
  transform:     '★',
  store:         '⇓',
};

function updatePhase(phase) {
  phaseValue.textContent = phase.replace(/_/g, ' ');
  phaseIcon.textContent  = PHASE_ICONS[phase] || '○';
}

// ── Mise à jour de l'état depuis Lua ─────────────────────────────────────────
window.addEventListener('message', (e) => {
  const { action, data } = e.data;

  if (action === 'toggleMenu') {
    if (data.visible) showMenu(); else hideMenu();
    return;
  }

  if (action === 'updateState') {
    const active = data.enabled;

    // Statut
    statusDot.classList.toggle('active', active);
    statusLabel.classList.toggle('active', active);
    statusLabel.textContent = active ? 'ACTIF' : 'INACTIF';
    toggleBtn.textContent   = active ? 'ARRETER' : 'DEMARRER';
    toggleBtn.classList.toggle('stop', active);

    // Phase
    updatePhase(data.phase || 'idle');

    // Stats
    statBle.textContent    = data.currentBle    ?? 0;
    statDonuts.textContent = data.currentDonuts ?? 0;
    statCycles.textContent = data.totalCycles   ?? 0;

    // Progression
    const max  = data.maxQuantity || 100;
    const ble  = data.currentBle  || 0;
    const pct  = Math.min(Math.round((ble / max) * 100), 100);
    progressFill.style.width = pct + '%';
    progressPct.textContent  = pct + '%';

    // Sliders (sync initiale seulement)
    if (data.maxQuantity  !== undefined) { sliderQty.value      = data.maxQuantity;  sliderQtyVal.textContent      = data.maxQuantity; }
    if (data.harvestCooldown !== undefined) { sliderCooldown.value = data.harvestCooldown; sliderCooldownVal.textContent = data.harvestCooldown; }
  }
});

// ── Bouton toggle ON/OFF ─────────────────────────────────────────────────────
toggleBtn.addEventListener('click', () => sendCallback('toggle'));

// ── Bouton fermer ────────────────────────────────────────────────────────────
document.getElementById('closeBtn').addEventListener('click', hideMenu);

// ── ESC ──────────────────────────────────────────────────────────────────────
document.addEventListener('keydown', (e) => {
  if (e.key === 'Escape') hideMenu();
});

// ── Boutons d'action manuelle ─────────────────────────────────────────────────
document.querySelectorAll('.btn-action[data-cb]').forEach((btn) => {
  btn.addEventListener('click', () => sendCallback(btn.dataset.cb));
});

// ── Sliders ──────────────────────────────────────────────────────────────────
sliderQty.addEventListener('input', () => {
  const v = parseInt(sliderQty.value, 10);
  sliderQtyVal.textContent = v;
  sendCallback('set_max_qty', { value: v });
});

sliderCooldown.addEventListener('input', () => {
  const v = parseInt(sliderCooldown.value, 10);
  sliderCooldownVal.textContent = v;
  sendCallback('set_cooldown', { value: v });
});
