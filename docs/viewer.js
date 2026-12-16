const get = id => document.getElementById(id);
const buttons = [...document.querySelectorAll('.strip button')];
const stage = get('stage');
const screenBox = get('screen');
const split = get('split');
const notes = {
  "pool": "Watch the blue tiles at the waterline and the pink flowers on the right.",
  "street": "Look at the van’s dark paint, the lettering on the bank and the road surface.",
  "lobby": "Check the teal window light and the fine metalwork along the corridor.",
  "coast": "Watch the water shift from green to blue beyond the helicopter.",
  "reflection": "Compare the jacket folds and the palm trees reflected in the glass.",
  "palms": "Compare the edges of the palm fronds against the clouds and the texture of the grass.",
  "studio": "Look at the blue display, then check the sunglasses and the shadows in the jacket.",
  "beach": "Follow the horizon from the orange umbrellas to the turquoise water by the lifeguard tower.",
  "skyline": "Compare the helicopter paint, then check the windows on the hotel behind it.",
  "night": "Look along the beachfront for cooler shadows and more distinct rooftop lights."
};
let current = 0;
let intended = 0;
let request = 0;

function showPage() {
  const page = location.hash === '#install' ? 'install' : 'compare';
  for (const link of document.querySelectorAll('nav a')) {
    const active = link.hash === '#' + page;
    get(link.hash.slice(1)).hidden = !active;
    if (active) link.setAttribute('aria-current', 'page');
    else link.removeAttribute('aria-current');
  }
  window.scrollTo(0, 0);
}
window.addEventListener('hashchange', showPage);
showPage();

function position() {
  const percent = split.valueAsNumber;
  stage.style.setProperty('--split', percent + '%');
  split.setAttribute('aria-valuetext', Math.round(percent) + '% ReShade off, ' + Math.round(100 - percent) + '% ZonXhader');
  const width = stage.clientWidth;
  for (const [selector, amount] of [['.original', percent], ['.graded', 100 - percent]]) {
    const label = stage.querySelector(selector);
    label.style.opacity = width * amount / 100 < label.offsetWidth + width * .02 + 6 ? 0 : 1;
  }
}
split.addEventListener('input', position);
if ('ResizeObserver' in window) new ResizeObserver(position).observe(stage);
else window.addEventListener('resize', position);

// Drag anywhere in the frame, even when the divider is at an edge.
function slide(event) {
  const rect = split.getBoundingClientRect();
  split.value = 100 * (event.clientX - rect.left) / rect.width;
  position();
}
split.addEventListener('pointerdown', event => {
  if (!event.isPrimary || event.button !== 0) return;
  event.preventDefault();
  split.focus({preventScroll:true});
  split.setPointerCapture(event.pointerId);
  slide(event);
});
split.addEventListener('pointermove', event => {
  if (split.hasPointerCapture(event.pointerId)) slide(event);
});
split.addEventListener('pointerup', event => {
  if (split.hasPointerCapture(event.pointerId)) split.releasePointerCapture(event.pointerId);
});
split.addEventListener('keydown', event => {
  const step = {ArrowLeft:-1, ArrowDown:-1, ArrowRight:1, ArrowUp:1}[event.key];
  if (!step) return;
  event.preventDefault();
  split.valueAsNumber += step * (event.shiftKey ? 10 : 1);
  position();
});
position();

async function changeScene(index) {
  intended = (index + buttons.length) % buttons.length;
  const token = ++request;
  const button = buttons[intended];
  const id = button.dataset.id;
  const name = button.textContent;
  get('error').hidden = true;
  stage.setAttribute('aria-busy', 'true');
  get('loading').hidden = true;
  const timer = setTimeout(() => {
    if (token !== request) return;
    get('loading').textContent = 'Loading ' + name + '…';
    get('loading').hidden = false;
  }, 300);
  try {
    // Decode both captures before swapping either side of the comparison.
    const pair = await Promise.all(['on', 'off'].map(async side => {
      const img = new Image();
      img.id = side;
      img.alt = name + (side === 'on' ? ' with ZonXhader' : ' without ReShade');
      img.src = 'scenes/' + id + '-' + side + '.webp';
      await img.decode();
      return img;
    }));
    if (request !== token) return;
    for (const img of pair) get(img.id).replaceWith(img);
    current = intended;
    get('num').textContent = String(current + 1).padStart(2, '0');
    get('title').textContent = name;
    get('detail').textContent = notes[id];
    for (const b of buttons) b.setAttribute('aria-pressed', b === button);
    const strip = button.parentElement;
    if (strip.scrollWidth > strip.clientWidth) {
      strip.scrollLeft += button.getBoundingClientRect().left - strip.getBoundingClientRect().left
        - (strip.clientWidth - button.clientWidth) / 2;
    }
  } catch {
    if (token !== request) return;
    intended = current;
    get('error').hidden = false;
  } finally {
    clearTimeout(timer);
    if (token === request) {
      get('loading').hidden = true;
      stage.removeAttribute('aria-busy');
    }
  }
}

buttons.forEach((b, i) => b.addEventListener('click', () => changeScene(i)));
get('prev').onclick = () => changeScene(intended - 1);
get('next').onclick = () => changeScene(intended + 1);

function syncFullscreen() {
  const expanded = !!document.fullscreenElement || screenBox.classList.contains('enlarged');
  const label = expanded ? 'Exit fullscreen' : 'Enter fullscreen';
  get('full').setAttribute('aria-label', label);
  get('full').title = label;
  get('full').querySelector('use').setAttribute('href', expanded ? '#shrink' : '#expand');
  document.querySelector('header').inert = expanded;
  for (const el of document.querySelectorAll('.heading,.strip')) el.inert = expanded;
}
document.addEventListener('fullscreenchange', syncFullscreen);
get('full').onclick = async () => {
  if (document.fullscreenElement) return document.exitFullscreen();
  if (!screenBox.classList.contains('enlarged') && document.fullscreenEnabled) {
    try { await screenBox.requestFullscreen(); return; }
    catch { /* Use the viewport when native fullscreen is unavailable. */ }
  }
  screenBox.classList.toggle('enlarged');
  syncFullscreen();
};
document.addEventListener('keydown', event => {
  if (get('compare').hidden || event.ctrlKey || event.altKey || event.metaKey) return;
  if (/^[0-9]$/.test(event.key)) changeScene((Number(event.key) || 10) - 1);
  if (event.key === 'Escape' && screenBox.classList.contains('enlarged')) get('full').click();
});
