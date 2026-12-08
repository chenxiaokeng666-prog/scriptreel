// 3D layer (three.js). A pure function of time t, driven by window.TL. Edit SHOTS for your film.
// Built-in props: a phone-style device with a live screen (CanvasTexture), a watch, a charger puck, soft shadows.
import * as THREE from 'three';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';

const TL = window.TL, S = TL.scenes, LIGHT = window.THEME === 'light';
const clamp = (x, a = 0, b = 1) => Math.min(b, Math.max(a, x)), lerp = (a, b, p) => a + (b - a) * p;
const eo = x => 1 - Math.pow(1 - x, 3), eo5 = x => 1 - Math.pow(1 - x, 5), eio = x => x < .5 ? 4 * x * x * x : 1 - Math.pow(-2 * x + 2, 3) / 2;
const V3 = (x, y, z) => new THREE.Vector3(x, y, z);

export function makeWorld(canvas, bloomCanvas) {
  const R = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true, preserveDrawingBuffer: true });
  R.setPixelRatio(1); R.setSize(1920, 1080, false); R.setClearColor(0, 0);
  R.toneMapping = THREE.ACESFilmicToneMapping; R.toneMappingExposure = 1.05; R.outputColorSpace = THREE.SRGBColorSpace;
  const scene = new THREE.Scene();
  scene.environment = new THREE.PMREMGenerator(R).fromScene(new RoomEnvironment(), 0.03).texture;
  const cam = new THREE.PerspectiveCamera(30, 16 / 9, 0.1, 400);
  const key = new THREE.DirectionalLight(0xffffff, 2.2); key.position.set(-6, 9, 8); scene.add(key);
  const fill = new THREE.DirectionalLight(0x8fb0ff, 0.6); fill.position.set(8, 2, 6); scene.add(fill);
  [[-10, 4, -8], [10, 3, -8]].forEach(p => { const l = new THREE.DirectionalLight(0xdfe8ff, LIGHT ? 0.8 : 2.6); l.position.set(...p); scene.add(l); });
  const flashL = new THREE.PointLight(0x7dffb0, 0, 30, 2); scene.add(flashL);

  const M = {
    body: new THREE.MeshPhysicalMaterial({ color: LIGHT ? 0x23272e : 0x4a515c, metalness: 1, roughness: 0.28, clearcoat: 0.4, envMapIntensity: 1.3 }),
    glass: new THREE.MeshPhysicalMaterial({ color: 0x020203, roughness: 0.04, clearcoat: 1, clearcoatRoughness: 0.02, envMapIntensity: 1.6 }),
    gloss: new THREE.MeshStandardMaterial({ color: 0, roughness: 0.03, transparent: true, opacity: 0.2, envMapIntensity: 2.2, depthWrite: false }),
    steel: new THREE.MeshPhysicalMaterial({ color: 0x9aa1ab, metalness: 1, roughness: 0.22, envMapIntensity: 1.4 }),
  };
  function rrShape(w, h, r) { const s = new THREE.Shape(), x = -w / 2, y = -h / 2;
    s.moveTo(x + r, y); s.lineTo(x + w - r, y); s.quadraticCurveTo(x + w, y, x + w, y + r); s.lineTo(x + w, y + h - r); s.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
    s.lineTo(x + r, y + h); s.quadraticCurveTo(x, y + h, x, y + h - r); s.lineTo(x, y + r); s.quadraticCurveTo(x, y, x + r, y); return s; }
  function flat(w, h, r) { const g = new THREE.ShapeGeometry(rrShape(w, h, r), 40), p = g.attributes.position, uv = g.attributes.uv;
    for (let i = 0; i < p.count; i++) uv.setXY(i, (p.getX(i) + w / 2) / w, (p.getY(i) + h / 2) / h); return g; }
  const shTex = (() => { const c = document.createElement('canvas'); c.width = c.height = 256; const x = c.getContext('2d'); const g = x.createRadialGradient(128, 128, 0, 128, 128, 128);
    g.addColorStop(0, 'rgba(0,0,0,.7)'); g.addColorStop(1, 'rgba(0,0,0,0)'); x.fillStyle = g; x.fillRect(0, 0, 256, 256); return new THREE.CanvasTexture(c); })();

  // device: rounded slab + glass + live screen. kind 'phone' (portrait) or 'watch'.
  function makeDevice(kind = 'phone') {
    const D = kind === 'phone' ? { w: 4.4, h: 9.0, r: 0.9, d: 0.32, bez: 0.22 } : { w: 3.9, h: 4.6, r: 1.05, d: 0.6, bez: 0.36 };
    const g = new THREE.Group();
    const body = new THREE.ExtrudeGeometry(rrShape(D.w - 0.4, D.h - 0.4, D.r - 0.2), { depth: D.d, bevelEnabled: true, bevelThickness: 0.2, bevelSize: 0.2, bevelSegments: 10, curveSegments: 40 }); body.center();
    g.add(new THREE.Mesh(body, M.body)); const front = D.d / 2 + 0.2;
    const gl = new THREE.Mesh(flat(D.w - 0.3, D.h - 0.3, D.r - 0.12), M.glass); gl.position.z = front + 0.001; g.add(gl);
    const cnv = document.createElement('canvas'); cnv.width = 540; cnv.height = Math.round(540 * (D.h - 2 * D.bez) / (D.w - 2 * D.bez));
    const tex = new THREE.CanvasTexture(cnv); tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 8;
    const disp = new THREE.Mesh(flat(D.w - 2 * D.bez, D.h - 2 * D.bez, Math.max(0.2, D.r - D.bez)), new THREE.MeshBasicMaterial({ map: tex, toneMapped: false })); disp.position.z = front + 0.004; g.add(disp);
    const gloss = new THREE.Mesh(flat(D.w - 0.3, D.h - 0.3, D.r - 0.12), M.gloss); gloss.position.z = front + 0.008; g.add(gloss);
    const btn = new THREE.Mesh(new THREE.BoxGeometry(0.14, kind === 'phone' ? 1.4 : 1.2, 0.3), M.steel); btn.position.set(D.w / 2 + 0.06, kind === 'phone' ? 1.6 : -0.5, 0); g.add(btn);
    const sh = new THREE.Mesh(new THREE.PlaneGeometry(D.w * 2.2, D.w * 0.8), new THREE.MeshBasicMaterial({ map: shTex, transparent: true, depthWrite: false, opacity: LIGHT ? 0.5 : 0 }));
    sh.rotation.x = -Math.PI / 2; sh.position.y = -D.h / 2 - 1.2; scene.add(sh);
    scene.add(g); return { g, sh, D, cnv, ctx: cnv.getContext('2d'), tex };
  }
  const KIND = TL.device || 'phone', phone = makeDevice(KIND === 'watch' ? 'watch' : 'phone');

  // live screen: a tiny "video" playing (gradient sky, moving product card, play bar) — replace with your own painter
  function paintPhone(t, p) {
    const x = phone.ctx, W = phone.cnv.width, H = phone.cnv.height;
    const g = x.createLinearGradient(0, 0, W, H); g.addColorStop(0, '#0f2a1d'); g.addColorStop(0.5, '#11391f'); g.addColorStop(1, '#22c55e'); x.fillStyle = g; x.fillRect(0, 0, W, H);
    for (let i = 0; i < 26; i++) { const a = (i * 137.5) % 360, rr = 60 + (i * 53) % 260, px = W / 2 + Math.cos((a + t * 40) * Math.PI / 180) * rr, py = H * 0.42 + Math.sin((a + t * 40) * Math.PI / 180) * rr * 0.6;
      x.fillStyle = `rgba(187,247,208,${0.25 + 0.25 * Math.sin(t * 3 + i)})`; x.beginPath(); x.arc(px, py, 4 + (i % 4), 0, 6.283); x.fill(); }
    const bob = Math.sin(t * 2.2) * 14; x.save(); x.translate(W / 2, H * 0.42 + bob); x.rotate(Math.sin(t * 1.3) * 0.12);
    x.fillStyle = '#ffffff'; x.shadowColor = 'rgba(0,0,0,.35)'; x.shadowBlur = 30; x.beginPath(); x.roundRect(-150, -190, 300, 380, 40); x.fill(); x.shadowBlur = 0;
    x.fillStyle = '#22c55e'; x.beginPath(); x.arc(0, -40, 70, 0, 6.283); x.fill(); x.fillStyle = '#fff'; x.beginPath(); x.moveTo(-22, -75); x.lineTo(34, -40); x.lineTo(-22, -5); x.closePath(); x.fill();
    x.fillStyle = '#0b0d10'; x.font = '800 40px -apple-system, Arial'; x.textAlign = 'center'; const brand = (TL.brand || 'NEW').toUpperCase(); x.font = `800 ${brand.length > 9 ? 30 : 40}px -apple-system, Arial`; x.fillText(brand, 0, 90); x.font = '600 24px -apple-system, Arial'; x.fillStyle = '#5b6472'; x.fillText(TL.tagline || 'launch video', 0, 128); x.restore();
    x.fillStyle = 'rgba(255,255,255,.25)'; x.fillRect(40, H - 90, W - 80, 10); x.fillStyle = '#ffffff'; x.fillRect(40, H - 90, (W - 80) * p, 10);
    x.font = '700 30px -apple-system, Arial'; x.textAlign = 'left'; x.fillText('▶  0:' + String(Math.floor(p * 45)).padStart(2, '0'), 40, H - 120);
    phone.tex.needsUpdate = true;
  }
  function setCam(pos, look, fov, ax, ay) { cam.fov = fov; cam.position.copy(pos); cam.lookAt(look); cam.setViewOffset(1920, 1080, 960 - ax, 540 - ay, 1920, 1080); cam.updateProjectionMatrix(); }
  const env = (t, a, b, i = 0.28, o = 0.22) => Math.min(eo(clamp((t - a) / i)), 1 - clamp((t - (b - o)) / o));

  // ---------- SHOTS: one function per scene name that shows 3D; return visibility 0..1 ----------
  // auto mode: TL.shots = { sceneName: { type: 'reveal'|'side', x: screenX } } (built from the script by build_timeline)
  const SHOTS = TL.shots ? Object.fromEntries(Object.entries(TL.shots).filter(() => KIND !== 'none').map(([n, s]) =>
      [n, (t, ab) => (s.type === 'reveal' ? reveal : side)(t, ab, s.x)])) : { reveal: (t, ab) => reveal(t, ab, 1380), how: (t, ab) => side(t, ab, 1500) };
  function reveal(t, [a, b], ax) {
      const u = t - a, p = eo5(clamp(u / 1.4)); phone.g.visible = true; phone.sh.visible = true;
      phone.g.position.set(0, Math.sin(u * 1.2) * 0.12, lerp(-60, 0, p)); phone.g.rotation.set(lerp(0.5, 0.05, p), lerp(-4.2, -0.32, p) + Math.sin(u * 0.6) * 0.06, lerp(0.3, 0, p));
      phone.sh.position.x = phone.g.position.x; paintPhone(t, clamp(u / (b - a)));
      flashL.intensity = 200 * Math.exp(-u * 4); flashL.position.set(0, 1, 7);
      setCam(V3(0, 0.3, lerp(34, 30, eio(clamp(u / (b - a))))), V3(0, 0, 0), 30, ax, 560); return env(t, a, b, 0.05);
  }
  function side(t, [a, b], ax) {
      const u = t - a; phone.g.visible = true; phone.sh.visible = true;
      const dir = ax < 960 ? -1 : 1; phone.g.position.set(0, Math.sin(u * 1.3) * 0.1, 0); phone.g.rotation.set(0.05, dir * lerp(0.5, 0.25, eio(clamp(u / (b - a)))), 0);
      phone.sh.position.x = 0; paintPhone(t, clamp(0.3 + u / 8));
      setCam(V3(0, 0.3, 33), V3(0, 0, 0), 30, ax, 590); return env(t, a, b);
  }

  const bctx = bloomCanvas.getContext('2d');
  function update(t) {
    const hit = Object.entries(S).find(([n, [a, b]]) => t >= a && t < b && SHOTS[n]);
    phone.g.visible = false; phone.sh.visible = false; flashL.intensity = 0;
    const vis = hit ? SHOTS[hit[0]](t, hit[1]) : 0;
    canvas.style.opacity = vis; bloomCanvas.style.opacity = LIGHT ? 0 : vis * 0.6;
    if (vis <= 0.001) { R.clear(); bctx.clearRect(0, 0, bloomCanvas.width, bloomCanvas.height); return; }
    R.render(scene, cam); bctx.clearRect(0, 0, bloomCanvas.width, bloomCanvas.height); if (!LIGHT) bctx.drawImage(canvas, 0, 0, bloomCanvas.width, bloomCanvas.height);
  }
  return { update };
}
