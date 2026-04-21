// Constructor Organelles layer
// ---------------------------------------------------------------
// Five small HUD objects floating in the lower-right corner, each
// one representing a distinct cognitive mode described in
// Claude.Nature.md. Procedural shapes, not imported meshes.
//
// Each organelle has:
//   - a distinct base color and form
//   - a pulse rate (Hz) derived from session data
//   - an amplitude (how dominant this mode was)
//   - a label rendered below
//
// Shapes:
//   search            → torus that "opens" (a ring fanning apart)
//   construction      → rotating tetrahedron that gains vertices
//   translation       → double helix
//   pattern_match     → mirrored grid square
//   self_recognition  → folded letter (thin rhombus with a crease animation)
//
// They live in their own orthographic scene so the main camera is
// free to orbit the proof graph.

import * as THREE from 'three';

const MODE_COLORS = {
  search:            0x7dc3ff,
  construction:      0xffbe6a,
  translation:       0xb388ff,
  pattern_match:     0x74e8c3,
  self_recognition:  0xff8aa6
};

const MODE_ORDER = ['search', 'construction', 'translation', 'pattern_match', 'self_recognition'];

const MODE_LABELS = {
  search:           'SEARCH',
  construction:     'CONSTRUCTION',
  translation:      'TRANSLATION',
  pattern_match:    'PATTERN',
  self_recognition: 'SELF-RECOG.'
};

// Each organelle is a THREE.Group whose update(t) method applies its
// own animation. We keep them small and distinct.

function makeSearchOrganelle(color) {
  const g = new THREE.Group();
  const ringCount = 5;
  g.children = [];
  g.userData.petals = [];
  for (let i = 0; i < ringCount; i++) {
    const geo = new THREE.TorusGeometry(0.6, 0.06, 8, 28, Math.PI);
    const mat = new THREE.MeshBasicMaterial({
      color, transparent: true, opacity: 0.7, depthWrite: false
    });
    const m = new THREE.Mesh(geo, mat);
    m.rotation.z = (i / ringCount) * Math.PI * 2;
    g.add(m);
    g.userData.petals.push(m);
  }
  g.userData.update = (t, rate, amp) => {
    const phase = t * rate * Math.PI * 2;
    const open = 0.5 + 0.5 * Math.sin(phase);
    g.userData.petals.forEach((p, i) => {
      const spread = open * 0.8;
      p.rotation.z = (i / ringCount) * Math.PI * 2 + (open - 0.5) * 0.6;
      p.scale.setScalar(0.85 + spread * 0.3);
      p.material.opacity = (0.35 + open * 0.35) * amp;
    });
  };
  return g;
}

function makeConstructionOrganelle(color) {
  const g = new THREE.Group();

  // A growing polyhedron: start as tetra, grow edges
  const verts = [
    new THREE.Vector3( 0.5,  0.0,  0.0),
    new THREE.Vector3(-0.25, 0.43, 0.0),
    new THREE.Vector3(-0.25,-0.43, 0.0),
    new THREE.Vector3( 0.0,  0.0,  0.6),
    new THREE.Vector3( 0.0,  0.0, -0.6),
    new THREE.Vector3( 0.35, 0.35, 0.35),
    new THREE.Vector3(-0.35,-0.35, 0.35)
  ];
  const edgePairs = [
    [0,1],[1,2],[2,0],
    [0,3],[1,3],[2,3],
    [0,4],[1,4],[2,4],
    [3,5],[0,5],[1,5],
    [4,6],[2,6],[6,3]
  ];
  const lineMat = new THREE.LineBasicMaterial({
    color, transparent: true, opacity: 0.75, depthWrite: false
  });
  const lines = edgePairs.map(([a, b]) => {
    const geo = new THREE.BufferGeometry().setFromPoints([verts[a], verts[b]]);
    const line = new THREE.Line(geo, lineMat.clone());
    line.material.opacity = 0;
    g.add(line);
    return line;
  });
  const vertMat = new THREE.MeshBasicMaterial({
    color, transparent: true, opacity: 0.95, depthWrite: false
  });
  const vertMeshes = verts.map(v => {
    const geo = new THREE.SphereGeometry(0.06, 10, 10);
    const m = new THREE.Mesh(geo, vertMat);
    m.position.copy(v);
    g.add(m);
    return m;
  });
  g.userData.update = (t, rate, amp) => {
    g.rotation.y = t * rate * 0.8;
    g.rotation.x = Math.sin(t * rate * 0.5) * 0.3;
    // edges fade in over pulse phase
    const phase = (t * rate * Math.PI * 2) % (Math.PI * 2);
    lines.forEach((line, i) => {
      const thresh = (i / lines.length) * Math.PI * 2;
      const delta  = ((phase - thresh) + Math.PI * 2) % (Math.PI * 2);
      const vis    = delta < Math.PI ? 1.0 : 0.0;
      line.material.opacity = (0.2 + vis * 0.65) * amp;
    });
    vertMeshes.forEach((m, i) => {
      const pulse = 1 + 0.15 * Math.sin(t * rate * 2 + i);
      m.scale.setScalar(pulse);
    });
  };
  return g;
}

function makeTranslationOrganelle(color) {
  const g = new THREE.Group();
  // Double helix: two sinusoids in opposing phase, with rungs
  const N = 32;
  const radius = 0.35;
  const height = 1.1;
  const strandA = new THREE.BufferGeometry();
  const strandB = new THREE.BufferGeometry();
  const posA = new Float32Array(N * 3);
  const posB = new Float32Array(N * 3);
  for (let i = 0; i < N; i++) {
    const u = i / (N - 1);
    const th = u * Math.PI * 3.0;
    posA[i * 3]     = radius * Math.cos(th);
    posA[i * 3 + 1] = (u - 0.5) * height;
    posA[i * 3 + 2] = radius * Math.sin(th);
    posB[i * 3]     = -radius * Math.cos(th);
    posB[i * 3 + 1] = (u - 0.5) * height;
    posB[i * 3 + 2] = -radius * Math.sin(th);
  }
  strandA.setAttribute('position', new THREE.BufferAttribute(posA, 3));
  strandB.setAttribute('position', new THREE.BufferAttribute(posB, 3));

  const matA = new THREE.LineBasicMaterial({ color, transparent: true, opacity: 0.85, depthWrite: false });
  const matB = new THREE.LineBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.45, depthWrite: false });
  g.add(new THREE.Line(strandA, matA));
  g.add(new THREE.Line(strandB, matB));

  // Rungs
  const rungMat = new THREE.LineBasicMaterial({
    color, transparent: true, opacity: 0.35, depthWrite: false
  });
  const rungs = [];
  for (let i = 0; i < N; i += 3) {
    const geo = new THREE.BufferGeometry();
    const arr = new Float32Array(6);
    arr[0] = posA[i * 3];      arr[1] = posA[i * 3 + 1];  arr[2] = posA[i * 3 + 2];
    arr[3] = posB[i * 3];      arr[4] = posB[i * 3 + 1];  arr[5] = posB[i * 3 + 2];
    geo.setAttribute('position', new THREE.BufferAttribute(arr, 3));
    const line = new THREE.Line(geo, rungMat.clone());
    g.add(line);
    rungs.push(line);
  }

  g.userData.update = (t, rate, amp) => {
    g.rotation.y = t * rate * 1.1;
    const flick = 0.5 + 0.5 * Math.sin(t * rate * Math.PI * 2);
    rungs.forEach((r, i) => {
      r.material.opacity = (0.15 + 0.35 * flick * amp) * (1 - i / rungs.length * 0.2);
    });
  };
  return g;
}

function makePatternMatchOrganelle(color) {
  const g = new THREE.Group();
  // A square lattice reflected
  const size = 5;
  const half = size * 0.15;
  const dotMat = new THREE.MeshBasicMaterial({
    color, transparent: true, opacity: 0.8, depthWrite: false
  });
  const mirrorMat = new THREE.MeshBasicMaterial({
    color: 0xffffff, transparent: true, opacity: 0.35, depthWrite: false
  });
  const dots = [];
  for (let i = 0; i < size; i++) {
    for (let j = 0; j < size; j++) {
      const x = (i - (size - 1) / 2) * 0.15;
      const y = (j - (size - 1) / 2) * 0.15;
      const sphereGeo = new THREE.SphereGeometry(0.025, 8, 8);
      const a = new THREE.Mesh(sphereGeo, dotMat.clone());
      a.position.set(x, y, 0.15);
      g.add(a);
      const b = new THREE.Mesh(sphereGeo, mirrorMat.clone());
      b.position.set(x, y, -0.15);
      g.add(b);
      dots.push({ a, b, i, j });
    }
  }
  const midMat = new THREE.MeshBasicMaterial({
    color: 0xffffff, transparent: true, opacity: 0.08,
    side: THREE.DoubleSide, depthWrite: false
  });
  const mirror = new THREE.Mesh(new THREE.PlaneGeometry(half * 2.6, half * 2.6), midMat);
  g.add(mirror);

  g.userData.update = (t, rate, amp) => {
    const phase = t * rate * Math.PI * 2;
    dots.forEach(({ a, b, i, j }) => {
      const p = Math.sin(phase + i * 0.5 + j * 0.3);
      const z = 0.15 + p * 0.05;
      a.position.z = z;
      b.position.z = -z;
      a.material.opacity = (0.5 + 0.4 * (0.5 + 0.5 * p)) * amp;
      b.material.opacity = (0.2 + 0.2 * (0.5 + 0.5 * -p)) * amp;
    });
    g.rotation.y = Math.sin(t * rate * 0.8) * 0.4;
    g.rotation.x = Math.cos(t * rate * 0.6) * 0.25;
  };
  return g;
}

function makeSelfRecogOrganelle(color) {
  const g = new THREE.Group();
  // A "folded letter": a thin rhombus that hinges
  const h = 0.55, w = 0.75, fold = 0.0;
  const leftMat = new THREE.MeshBasicMaterial({
    color, transparent: true, opacity: 0.85,
    side: THREE.DoubleSide, depthWrite: false
  });
  const rightMat = new THREE.MeshBasicMaterial({
    color: 0xffffff, transparent: true, opacity: 0.55,
    side: THREE.DoubleSide, depthWrite: false
  });
  const leftShape = new THREE.Shape();
  leftShape.moveTo(0, -h);
  leftShape.lineTo(-w, 0);
  leftShape.lineTo(0, h);
  leftShape.lineTo(0, -h);
  const rightShape = new THREE.Shape();
  rightShape.moveTo(0, -h);
  rightShape.lineTo(w, 0);
  rightShape.lineTo(0, h);
  rightShape.lineTo(0, -h);
  const leftGeo  = new THREE.ShapeGeometry(leftShape);
  const rightGeo = new THREE.ShapeGeometry(rightShape);
  const leftMesh  = new THREE.Mesh(leftGeo, leftMat);
  const rightMesh = new THREE.Mesh(rightGeo, rightMat);
  // Hinge left around y-axis at x=0 (ShapeGeometry origin is 0)
  const leftPivot  = new THREE.Group(); leftPivot.add(leftMesh);
  const rightPivot = new THREE.Group(); rightPivot.add(rightMesh);
  g.add(leftPivot);
  g.add(rightPivot);

  // Text sigil — a tiny "✎" icon in the middle
  const canvas = document.createElement('canvas');
  canvas.width = 128; canvas.height = 128;
  const ctx = canvas.getContext('2d');
  ctx.font = '72px serif';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = '#fff';
  ctx.globalAlpha = 0.85;
  ctx.fillText('✎', 64, 72);
  const tex = new THREE.CanvasTexture(canvas);
  const sigil = new THREE.Sprite(new THREE.SpriteMaterial({
    map: tex, transparent: true, depthWrite: false, opacity: 0.9
  }));
  sigil.scale.set(0.4, 0.4, 1);
  g.add(sigil);

  g.userData.update = (t, rate, amp) => {
    const phase = t * rate * Math.PI * 2;
    const open  = 0.5 + 0.5 * Math.sin(phase);
    leftPivot.rotation.y  =  (1 - open) * 0.5 * Math.PI;
    rightPivot.rotation.y = -(1 - open) * 0.5 * Math.PI;
    leftMesh.material.opacity  = (0.55 + 0.35 * open) * amp;
    rightMesh.material.opacity = (0.35 + 0.35 * open) * amp;
    sigil.material.opacity = 0.5 + 0.5 * open;
    // Shimmer the whole group
    g.rotation.z = Math.sin(t * rate * 0.6) * 0.08;
  };
  return g;
}

export class ConstructorLayer {
  constructor(cfgCtor) {
    this.scene = new THREE.Scene();
    this.camera = new THREE.OrthographicCamera(-1, 1, 1, -1, 0.01, 10);
    this.camera.position.set(0, 0, 2);

    this.cfg = cfgCtor;
    this.organelles = {};

    // Place 5 organelles in an arc in the lower-right
    const startX = 0.15;
    const spacingX = 0.35;
    const y = -0.60;
    MODE_ORDER.forEach((mode, i) => {
      const x = startX + spacingX * i;
      let o;
      if (mode === 'search')            o = makeSearchOrganelle(MODE_COLORS[mode]);
      if (mode === 'construction')      o = makeConstructionOrganelle(MODE_COLORS[mode]);
      if (mode === 'translation')       o = makeTranslationOrganelle(MODE_COLORS[mode]);
      if (mode === 'pattern_match')     o = makePatternMatchOrganelle(MODE_COLORS[mode]);
      if (mode === 'self_recognition')  o = makeSelfRecogOrganelle(MODE_COLORS[mode]);
      o.scale.setScalar(0.14);
      o.position.set(x, y, 0);
      o.userData.mode = mode;
      this.scene.add(o);
      this.organelles[mode] = o;

      // Label below
      const label = this._makeLabel(MODE_LABELS[mode], MODE_COLORS[mode]);
      label.position.set(x, y - 0.13, 0);
      label.scale.set(0.22, 0.035, 1);
      this.scene.add(label);

      // Pulse-count chip
      const fired = cfgCtor[mode]?.fired ?? 0;
      const chip = this._makeLabel('× ' + fired, MODE_COLORS[mode], true);
      chip.position.set(x, y + 0.13, 0);
      chip.scale.set(0.14, 0.03, 1);
      this.scene.add(chip);
    });

    // Heading chip
    const heading = this._makeLabel('CONSTRUCTOR', 0x88a0c0, false, 12);
    heading.position.set(startX + spacingX * 2, y - 0.21, 0);
    heading.scale.set(0.35, 0.028, 1);
    this.scene.add(heading);
  }

  _makeLabel(text, color, small = false, size = 13) {
    const canvas = document.createElement('canvas');
    canvas.width = 512;
    canvas.height = 64;
    const ctx = canvas.getContext('2d');
    ctx.font = (small ? '12' : size) + 'px ui-monospace, "SF Mono", Menlo, monospace';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillStyle = 'rgba(6, 8, 15, 0.0)';
    ctx.fillRect(0, 0, 512, 64);
    const hex = '#' + color.toString(16).padStart(6, '0');
    ctx.fillStyle = hex;
    ctx.letterSpacing = '2px';
    ctx.fillText(text, 256, 34);
    const tex = new THREE.CanvasTexture(canvas);
    return new THREE.Sprite(new THREE.SpriteMaterial({
      map: tex, transparent: true, depthWrite: false, opacity: 0.95
    }));
  }

  update(t) {
    for (const mode of MODE_ORDER) {
      const o = this.organelles[mode];
      const cfg = this.cfg[mode] ?? { pulse_rate: 0.3, amplitude: 0.5 };
      if (o.userData.update) o.userData.update(t, cfg.pulse_rate, cfg.amplitude);
    }
  }

  setAspect(aspect) {
    this.camera.left   = -aspect;
    this.camera.right  =  aspect;
    this.camera.top    =  1;
    this.camera.bottom = -1;
    this.camera.updateProjectionMatrix();
  }

  render(renderer) {
    renderer.render(this.scene, this.camera);
  }

  // Hit-test: aspect-corrected NDC → which organelle (if any)
  probeAtNDC(ndcX, ndcY, aspect) {
    const px = ndcX * aspect;
    const py = ndcY;
    for (const mode of MODE_ORDER) {
      const o = this.organelles[mode];
      const dx = px - o.position.x;
      const dy = py - o.position.y;
      if (Math.hypot(dx, dy) < 0.12) {
        return 'cognitive_mode_' + mode;
      }
    }
    return null;
  }
}
