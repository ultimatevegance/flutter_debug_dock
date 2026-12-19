const root = document.documentElement;
const url = new URL(location.href);
const chinese = url.searchParams.get('lang') === 'zh';
const language = document.querySelector('.language');

// Only an explicit language link overrides the English page.
if (chinese) {
  root.lang = 'zh-Hans';
  document.title = 'Debug Dock • Flutter 应用内调试工具';
  document.querySelectorAll('[data-zh]').forEach(el => el.textContent = el.dataset.zh);
  document.querySelectorAll('[data-alt]').forEach(el => el.alt = el.dataset.alt);
  document.querySelectorAll('[data-label]').forEach(el => el.setAttribute('aria-label', el.dataset.label));
  document.querySelectorAll('[data-zh-href]').forEach(el => el.href = el.dataset.zhHref);
  language.querySelector('span').textContent = 'EN';
  language.lang = language.hreflang = 'en';
  url.searchParams.delete('lang');
} else {
  url.searchParams.set('lang', 'zh');
}
language.addEventListener('click', () => {
  url.hash = location.hash;
  language.href = url.href;
});
language.href = url.href;

const themeButton = document.querySelector('.theme');
const systemTheme = matchMedia('(prefers-color-scheme: dark)');
const motion = matchMedia('(prefers-reduced-motion: no-preference)');
const screenshots = document.querySelectorAll('.phone picture, .gallery picture');
function syncTheme() {
  const dark = root.dataset.theme ? root.dataset.theme === 'dark' : systemTheme.matches;
  themeButton.setAttribute('aria-pressed', String(dark));
  // The browser chooses the system version until the visitor overrides it.
  screenshots.forEach(picture => {
    const source = picture.querySelector('source');
    if (root.dataset.theme) source.media = dark ? 'all' : 'not all';
    picture.closest('a').href = dark ? source.srcset : picture.querySelector('img').src;
  });
  if (dialog.open) showSlide(current);
}
function toggleTheme() {
  root.dataset.theme = themeButton.getAttribute('aria-pressed') === 'true' ? 'light' : 'dark';
  try { localStorage.setItem('debug-dock-theme', root.dataset.theme); } catch {}
  syncTheme();
}
themeButton.addEventListener('click', () => {
  if (!document.startViewTransition || !motion.matches) return toggleTheme();
  document.startViewTransition(toggleTheme);
});
systemTheme.addEventListener('change', syncTheme);

// The comparison is a local preview. It never writes to the page preference.
const comparison = document.querySelector('.comparison');
const slider = comparison.querySelector('input');
const presets = document.querySelectorAll('[data-split]');
function previewSplit(value, animate = false) {
  comparison.classList.remove('previewing');
  comparison.classList.toggle('sliding', animate);
  comparison.style.setProperty('--split', value + '%');
  slider.value = value;
  slider.setAttribute('aria-valuetext', chinese
    ? '浅色 ' + value + '%，深色 ' + (100 - value) + '%'
    : value + '% light, ' + (100 - value) + '% dark');
  const selected = value === 0 || value === 100 ? value : 50;
  presets.forEach(button => {
    button.setAttribute('aria-pressed', String(Number(button.dataset.split) === selected));
  });
}
slider.addEventListener('input', () => previewSplit(slider.valueAsNumber));
presets.forEach(button => {
  button.addEventListener('click', () => previewSplit(Number(button.dataset.split), true));
});
previewSplit(slider.valueAsNumber);

// Demonstrate the divider once, then leave it entirely under the visitor's control.
if (motion.matches && 'IntersectionObserver' in window) {
  const reveal = new IntersectionObserver(async ([entry]) => {
    if (entry.intersectionRatio < .45) return;
    reveal.disconnect();
    try {
      await Promise.all([...comparison.querySelectorAll('img')].map(img => img.decode()));
    } catch { return; }
    if (motion.matches && slider.valueAsNumber === 50 && !comparison.matches(':focus-within, .sliding')) {
      comparison.classList.add('previewing');
    }
  }, {threshold: .45});
  reveal.observe(comparison);
  slider.addEventListener('pointerdown', () => comparison.classList.remove('previewing'));
  comparison.addEventListener('animationend', () => comparison.classList.remove('previewing'));
}

const menu = document.querySelector('.menu');
const nav = document.querySelector('#nav');
function setMenu(open) {
  menu.setAttribute('aria-expanded', String(open));
  menu.querySelector('use').setAttribute('href', '#' + (open ? 'x' : 'menu-2'));
  nav.classList.toggle('open', open);
}
menu.addEventListener('click', () => {
  const open = !nav.classList.contains('open');
  setMenu(open);
  if (open) nav.querySelector('a').focus({preventScroll: true});
});
document.addEventListener('click', event => {
  if (nav.classList.contains('open') && !menu.contains(event.target)) setMenu(false);
});
document.addEventListener('keydown', event => {
  if (event.key === 'Escape' && nav.classList.contains('open')) {
    setMenu(false);
    menu.focus();
  }
});
document.addEventListener('focusin', event => {
  if (nav.classList.contains('open') && !event.target.closest('header')) setMenu(false);
});

// Leave the cards as direct image links when scripting is unavailable.
const gallery = document.querySelector('.gallery');
const cards = [...gallery.querySelectorAll('a')];
const back = document.querySelector('#features .prev');
const forward = document.querySelector('#features .next');
function updateArrows() {
  back.disabled = gallery.scrollLeft <= 1;
  forward.disabled = gallery.scrollLeft + gallery.clientWidth >= gallery.scrollWidth - 1;
}
function moveGallery(direction) {
  gallery.scrollBy({left: direction * (cards[1].offsetLeft - cards[0].offsetLeft)});
}
back.addEventListener('click', () => moveGallery(-1));
forward.addEventListener('click', () => moveGallery(1));
gallery.addEventListener('scroll', updateArrows, {passive: true});
new ResizeObserver(updateArrows).observe(gallery);

const dialog = document.querySelector('dialog');
const image = dialog.querySelector('.slide');
// Start the tour on the tool list while keeping Network first in the gallery.
const home = document.querySelector('#dock');
const slides = [home, ...cards.filter(card => card !== home)];
let current;

function showSlide(index) {
  current = (index + slides.length) % slides.length;
  const card = slides[current];
  image.src = card.href;
  image.alt = card.querySelector('img').alt;
  dialog.querySelector('.full').href = card.href;
  dialog.querySelector('.counter').textContent = (current + 1) + ' / ' + slides.length;
  dialog.querySelector('#slide-name').textContent = card.querySelector('h3').textContent;
  dialog.querySelector('#slide-description').textContent = card.querySelector('p').textContent;
}
function openTour(event, start) {
  if (event.metaKey || event.ctrlKey || event.shiftKey || !dialog.showModal) return;
  event.preventDefault();
  showSlide(start);
  dialog.showModal();
}
slides.forEach((card, index) => card.addEventListener('click', event => openTour(event, index)));
document.querySelectorAll('[data-tour]').forEach(link => {
  link.addEventListener('click', event => openTour(event, 0));
});
dialog.querySelector('.close').addEventListener('click', () => dialog.close());
dialog.querySelector('.prev').addEventListener('click', () => showSlide(current - 1));
dialog.querySelector('.next').addEventListener('click', () => showSlide(current + 1));
dialog.addEventListener('click', event => {
  if (event.target === dialog) dialog.close();
});
dialog.addEventListener('keydown', event => {
  if (event.key === 'ArrowLeft') showSlide(current - 1);
  if (event.key === 'ArrowRight') showSlide(current + 1);
});
let touch;
image.addEventListener('touchstart', event => {
  touch = event.touches.length === 1 ? event.touches[0] : null;
}, {passive: true});
image.addEventListener('touchend', event => {
  if (!touch) return;
  const dx = event.changedTouches[0].clientX - touch.clientX;
  const dy = event.changedTouches[0].clientY - touch.clientY;
  if (Math.abs(dx) > 45 && Math.abs(dx) > Math.abs(dy)) showSlide(current + (dx < 0 ? 1 : -1));
  touch = null;
});

const notice = document.querySelector('.notice');
let hideNotice;
document.querySelectorAll('.copy').forEach(button => {
  button.addEventListener('click', async () => {
    const code = button.closest('.snippet').querySelector('code');
    try {
      await navigator.clipboard.writeText(code.textContent);
      notice.textContent = chinese ? '已复制到剪贴板' : 'Copied to clipboard';
    } catch {
      const range = document.createRange();
      range.selectNodeContents(code);
      const selection = window.getSelection();
      selection.removeAllRanges();
      selection.addRange(range);
      notice.textContent = chinese ? '代码已选中，请手动复制' : 'Code selected. Use Copy to copy it manually.';
    }
    clearTimeout(hideNotice);
    hideNotice = setTimeout(() => notice.textContent = '', 2300);
  });
});

syncTheme();
root.classList.add('ready');

async function updateDownloads() {
  try {
    const response = await fetch('https://pub.dev/api/packages/flutter_debug_dock/score', {
      referrerPolicy: 'no-referrer',
      signal: AbortSignal.timeout(6000),
    });
    if (!response.ok) return;
    const { downloadCount30Days: count } = await response.json();
    if (!Number.isSafeInteger(count) || count < 0) return;
    document.querySelector('.download-count').textContent = count.toLocaleString(root.lang);
    if (!chinese && count === 1) document.querySelector('#stats-title').textContent = 'Download in the last 30 days';
  } catch {
    // The link to pub.dev still works when the count is unavailable.
  }
}
updateDownloads();
