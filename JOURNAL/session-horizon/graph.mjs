// Proof Graph layer
// ---------------------------------------------------------------
// 3D force-directed graph of the session's touched nodes.
// Uses a simple Verlet-ish spring/repulsion sim running each frame
// until settled, then continuing on a weak thermostat for organic
// motion. All rendering is vanilla Three.js — spheres + line segments.
//
// Node meaning:
//   position.xyz = force-sim layout (reshuffled on session change)
//   color        = domain hue
//   size         = difficulty factor
//   glow         = contagion depth / touched-this-session
//   halo         = this-session-touched pulse
//
// Edge meaning:
//   depends  → thin cyan line
//   affects  → thinner gray line
//   audited  → pink dotted glow (the detectors' reach)

import * as THREE from 'three';

const DOMAIN_COLORS = {
  analysis:    0x71e1f7,
  computation: 0x22dd77,
  qft:         0xffcc00,
  ym:          0xff8844,
  rh:          0xaa55ff,
  targets:     0xff5599,
  tooling:     0x6ae0b0
};

const DIFFICULTY_SCALE = {
  trivial:    0.55,
  easy:       0.7,
  medium:     0.85,
  hard:       1.0,
  'very-hard':1.2,
  millennium: 1.55
};

const EDGE_COLORS = {
  depends: 0x88c0ff,
  affects: 0x667088,
  audited: 0xff99cc
};

export class GraphLayer {
  constructor(data) {
    this.data = data;
    this.scene = new THREE.Scene();

    // Camera — perspective, positioned to frame the graph centrally
    this.camera = new THREE.PerspectiveCamera(50, 1, 0.1, 1000);
    this.camera.position.set(0, 0, 8);
    this.camera.lookAt(0, 0, 0);

    // Lighting
    this.scene.add(new THREE.AmbientLight(0xffffff, 0.4));
    const key = new THREE.DirectionalLight(0xffffff, 0.6);
    key.position.set(3, 4, 5);
    this.scene.add(key);
    const rim = new THREE.DirectionalLight(0x88aaff, 0.3);
    rim.position.set(-3, -1, -2);
    this.scene.add(rim);

    // Node state — { id, pos, vel, mesh, halo, data }
    this.nodes = new Map();
    this.nodeList = [];
    this.edges = [];
    this.edgeMeshes = [];

    this._buildNodes();
    this._buildEdges();

    this._raycaster = new THREE.Raycaster();
    this._pointer = new THREE.Vector2();

    // Camera orbit
    this._orbit = { theta: 0, phi: 0, radius: 8, target: new THREE.Vector3() };

    // Settle the sim for a few hundred iterations to get a nice initial layout
    for (let i = 0; i < 300; i++) this._step(1.0);
  }

  _buildNodes() {
    const nodes = this.data.nodes;
    const n = nodes.length;

    const geo = new THREE.IcosahedronGeometry(1.0, 2);

    nodes.forEach((nd, i) => {
      const domainColor = DOMAIN_COLORS[nd.domain] ?? 0xbbbbbb;
      const diff = DIFFICULTY_SCALE[nd.difficulty] ?? 0.85;
      const baseSize = 0.22 * diff;
      const touched = !!nd.touched_this_session;

      // Initial random position inside a sphere of radius ~2
      const theta = (i / n) * Math.PI * 2;
      const phi = Math.acos(2 * ((i + 0.5) / n) - 1);
      const r = 2.2;
      const pos = new THREE.Vector3(
        r * Math.sin(phi) * Math.cos(theta),
        r * Math.sin(phi) * Math.sin(theta) + (Math.random() - 0.5) * 0.6,
        r * Math.cos(phi)
      );

      // Material: lit color, slightly emissive, more so if touched
      const mat = new THREE.MeshPhysicalMaterial({
        color: domainColor,
        emissive: domainColor,
        emissiveIntensity: touched ? 0.45 : 0.08,
        roughness: 0.45,
        metalness: 0.1,
        clearcoat: 0.3,
        clearcoatRoughness: 0.2
      });

      const mesh = new THREE.Mesh(geo, mat);
      mesh.position.copy(pos);
      mesh.scale.setScalar(baseSize);
      mesh.userData.nodeId = nd.id;
      this.scene.add(mesh);

      // Halo for touched nodes
      let halo = null;
      if (touched) {
        const haloGeo = new THREE.RingGeometry(baseSize * 1.6, baseSize * 1.8, 48);
        const haloMat = new THREE.MeshBasicMaterial({
          color: domainColor,
          side: THREE.DoubleSide,
          transparent: true,
          opacity: 0.35,
          depthWrite: false
        });
        halo = new THREE.Mesh(haloGeo, haloMat);
        halo.position.copy(pos);
        this.scene.add(halo);
      }

      // Label sprite (a canvas texture)
      const label = this._makeLabel(nd.name.replace(/_unconditional$/, ''), nd.difficulty);
      label.position.copy(pos);
      label.position.y += baseSize + 0.25;
      this.scene.add(label);

      const state = {
        id: nd.id,
        data: nd,
        pos,
        vel: new THREE.Vector3(),
        mesh,
        halo,
        label,
        baseSize,
        touched
      };
      this.nodes.set(nd.id, state);
      this.nodeList.push(state);
    });
  }

  _makeLabel(text, difficulty) {
    // Shorten long names
    const short = text.length > 26 ? text.slice(0, 24) + '…' : text;
    const canvas = document.createElement('canvas');
    const scale = 2;
    canvas.width = 512 * scale;
    canvas.height = 64 * scale;
    const ctx = canvas.getContext('2d');
    ctx.scale(scale, scale);
    ctx.font = '13px ui-monospace, "SF Mono", Menlo, monospace';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    // halo
    ctx.fillStyle = 'rgba(6, 8, 15, 0.65)';
    ctx.fillRect(0, 0, 512, 64);
    // text
    ctx.fillStyle = difficulty === 'millennium' ? '#ffd070' : '#d7e3f2';
    ctx.fillText(short, 256, 32);

    const tex = new THREE.CanvasTexture(canvas);
    tex.needsUpdate = true;
    const mat = new THREE.SpriteMaterial({ map: tex, depthWrite: false, transparent: true });
    const spr = new THREE.Sprite(mat);
    spr.scale.set(1.6, 0.2, 1);
    return spr;
  }

  _buildEdges() {
    const edges = this.data.edges ?? [];
    edges.forEach(e => {
      const a = this.nodes.get(e.src);
      const b = this.nodes.get(e.dst);
      if (!a || !b) return;
      const color = EDGE_COLORS[e.kind] ?? 0x556070;
      const opacity = e.kind === 'audited' ? 0.35 : (e.kind === 'affects' ? 0.5 : 0.7);

      const geo = new THREE.BufferGeometry();
      geo.setAttribute('position', new THREE.BufferAttribute(new Float32Array(6), 3));

      const mat = new THREE.LineBasicMaterial({
        color, transparent: true, opacity, depthWrite: false
      });
      const line = new THREE.Line(geo, mat);
      this.scene.add(line);

      this.edges.push({ a, b, kind: e.kind });
      this.edgeMeshes.push(line);
    });
  }

  // Single integration step of the force sim
  _step(dt) {
    const nodes = this.nodeList;
    const N = nodes.length;

    // Repulsion
    const kRep = 0.8;
    for (let i = 0; i < N; i++) {
      for (let j = i + 1; j < N; j++) {
        const a = nodes[i], b = nodes[j];
        const dx = a.pos.x - b.pos.x;
        const dy = a.pos.y - b.pos.y;
        const dz = a.pos.z - b.pos.z;
        let d2 = dx * dx + dy * dy + dz * dz;
        if (d2 < 0.05) d2 = 0.05;
        const inv = 1.0 / Math.sqrt(d2);
        const f = (kRep / d2) * dt;
        a.vel.x += dx * inv * f;
        a.vel.y += dy * inv * f;
        a.vel.z += dz * inv * f;
        b.vel.x -= dx * inv * f;
        b.vel.y -= dy * inv * f;
        b.vel.z -= dz * inv * f;
      }
    }

    // Spring attraction along edges
    const kSpring = 0.12;
    const restLen = 1.4;
    for (const e of this.edges) {
      const dx = e.a.pos.x - e.b.pos.x;
      const dy = e.a.pos.y - e.b.pos.y;
      const dz = e.a.pos.z - e.b.pos.z;
      const d = Math.sqrt(dx * dx + dy * dy + dz * dz) || 0.001;
      const diff = d - restLen;
      const f = kSpring * diff * dt;
      const ux = dx / d, uy = dy / d, uz = dz / d;
      e.a.vel.x -= ux * f;
      e.a.vel.y -= uy * f;
      e.a.vel.z -= uz * f;
      e.b.vel.x += ux * f;
      e.b.vel.y += uy * f;
      e.b.vel.z += uz * f;
    }

    // Weak centering gravity
    const kCenter = 0.04;
    for (const n of nodes) {
      n.vel.x -= n.pos.x * kCenter * dt;
      n.vel.y -= n.pos.y * kCenter * dt;
      n.vel.z -= n.pos.z * kCenter * dt;
    }

    // Damping + integrate
    const damp = 0.88;
    for (const n of nodes) {
      n.vel.multiplyScalar(damp);
      n.pos.addScaledVector(n.vel, dt);
    }
  }

  update(t, dt) {
    // Keep the sim warm, but softened so motion is organic, not chaotic
    this._step(Math.min(dt, 0.08) * 0.3);

    // Sync meshes to positions
    for (const n of this.nodeList) {
      n.mesh.position.copy(n.pos);
      if (n.halo) {
        n.halo.position.copy(n.pos);
        // gentle halo pulse at ~0.5 Hz
        const pulse = 1 + 0.12 * Math.sin(t * 2.8 + n.pos.x * 3);
        n.halo.scale.setScalar(pulse);
        n.halo.material.opacity = 0.22 + 0.18 * (0.5 + 0.5 * Math.sin(t * 1.8 + n.pos.y * 4));
        // make halo face camera
        n.halo.lookAt(this.camera.position);
      }
      // label follows node
      n.label.position.set(n.pos.x, n.pos.y + n.baseSize + 0.25, n.pos.z);

      // touched nodes pulse their emissive
      if (n.touched) {
        const p = 0.35 + 0.25 * (0.5 + 0.5 * Math.sin(t * 2.2 + n.pos.z * 5));
        n.mesh.material.emissiveIntensity = p;
      }
    }

    // Update edge geometry
    this.edgeMeshes.forEach((line, i) => {
      const e = this.edges[i];
      const pos = line.geometry.attributes.position;
      pos.array[0] = e.a.pos.x;
      pos.array[1] = e.a.pos.y;
      pos.array[2] = e.a.pos.z;
      pos.array[3] = e.b.pos.x;
      pos.array[4] = e.b.pos.y;
      pos.array[5] = e.b.pos.z;
      pos.needsUpdate = true;
    });

    // Orbit camera: slow revolve + mouse influence
    this._orbit.theta += dt * 0.08;
    const r = this._orbit.radius;
    const th = this._orbit.theta;
    const ph = this._orbit.phi;
    this.camera.position.set(
      r * Math.cos(ph) * Math.sin(th),
      r * Math.sin(ph),
      r * Math.cos(ph) * Math.cos(th)
    );
    this.camera.lookAt(0, 0, 0);
  }

  setAspect(aspect) {
    this.camera.aspect = aspect;
    this.camera.updateProjectionMatrix();
  }

  // Apply a camera nudge from pointer (parallax)
  nudge(ndcX, ndcY) {
    this._orbit.phi = THREE.MathUtils.clamp(ndcY * 0.35, -0.9, 0.9);
    this._orbit.theta += ndcX * 0.001;
  }

  // Raycast to find the node under the pointer
  pickAtNDC(ndcX, ndcY) {
    this._pointer.set(ndcX, ndcY);
    this._raycaster.setFromCamera(this._pointer, this.camera);
    const meshes = this.nodeList.map(n => n.mesh);
    const hits = this._raycaster.intersectObjects(meshes, false);
    if (hits.length > 0) {
      return hits[0].object.userData.nodeId;
    }
    return null;
  }

  getNode(id) {
    return this.nodes.get(id);
  }

  render(renderer) {
    renderer.render(this.scene, this.camera);
  }
}
