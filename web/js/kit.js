// One line messages and the sounds. Nothing here runs on its own; every change comes from a message.
(() => {
  const el = id => document.getElementById(id);
  const handlers = {};
  let toastTimer;

  handlers.toast = m => {
    const box = el('toast');
    box.textContent = m.text; box.dataset.kind = m.kind || ''; box.classList.add('on');
    clearTimeout(toastTimer); toastTimer = setTimeout(() => box.classList.remove('on'), m.time || 4000);
  };

  // sounds: decoded on first use, the audio engine sleeps while nothing plays
  const buffers = {};
  let ctx, out, sleep, busy = 0;
  function wake() {
    clearTimeout(sleep);
    if (!ctx) { ctx = new AudioContext(); out = ctx.createDynamicsCompressor(); out.threshold.value = -12; out.ratio.value = 4; out.connect(ctx.destination); }
    if (ctx.state === 'suspended') ctx.resume();
  }
  function rest() { clearTimeout(sleep); sleep = setTimeout(() => { if (ctx && !busy) ctx.suspend(); }, 2500); }
  const load = name => buffers[name] ||= fetch(`sounds/${name}.ogg`).then(r => r.arrayBuffer()).then(b => ctx.decodeAudioData(b)).catch(() => null);

  handlers.hit = async m => {
    wake();
    const buffer = await load(m.name); if (!buffer) return rest();
    const g = ctx.createGain(), src = ctx.createBufferSource();
    g.gain.value = m.v; g.connect(out); src.buffer = buffer; src.playbackRate.value = m.rate * (0.97 + Math.random() * 0.06); src.connect(g); src.start();
    busy++; src.onended = () => { g.disconnect(); busy--; rest(); };
  };
  window.addEventListener('message', e => { const h = e.data && handlers[e.data.a]; if (h) h(e.data); });
})();
