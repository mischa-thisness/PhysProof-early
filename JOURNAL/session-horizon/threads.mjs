// Letter-Thread layer
// ---------------------------------------------------------------
// Thin glowing threads on the left and right screen edges,
// representing narrative continuity to adjacent sessions — the
// "letters to the next me" that Claude.Nature.md describes.
//
// Left threads point to sessions this one depended on.
// Right threads point to sessions this one enabled.
//
// Visual:
//   - faint animated line (moving "light packets" along the path)
//   - compact label with session number
//   - hover increases opacity and shows a tooltip
//
// All rendering is Canvas2D on an overlay <canvas>, which is
// simpler than shoehorning HUD threads into WebGL and gives us
// nicer text rendering.

export class ThreadsLayer {
  constructor(canvas, cfgThreads) {
    this.canvas = canvas;
    this.ctx = canvas.getContext('2d');
    this.cfg = cfgThreads;

    this.threads = [];
    (cfgThreads.prev ?? []).forEach(t => {
      this.threads.push({ ...t, side: 'prev' });
    });
    (cfgThreads.next ?? []).forEach(t => {
      this.threads.push({ ...t, side: 'next' });
    });

    this._pointer = { x: -1, y: -1, inside: false };
  }

  setPointer(x, y, inside) {
    this._pointer.x = x;
    this._pointer.y = y;
    this._pointer.inside = inside;
  }

  // Returns a concept id when the pointer is hovering a thread,
  // e.g. 'thread_prev_245'; otherwise null.
  probeAtPixel(x, y) {
    const hit = this._hit(x, y);
    if (!hit) return null;
    return `thread_${hit.side}_${hit.session}`;
  }

  _hit(px, py) {
    const w = this.canvas.width;
    const h = this.canvas.height;
    const perSide = { prev: 0, next: 0 };
    const counts = {
      prev: this.threads.filter(t => t.side === 'prev').length,
      next: this.threads.filter(t => t.side === 'next').length
    };
    for (const t of this.threads) {
      const i = perSide[t.side]++;
      const slot = i - (counts[t.side] - 1) / 2;
      const y = h / 2 + slot * 40;
      const x1 = t.side === 'prev' ? 0 : w;
      const x2 = t.side === 'prev' ? 120 : w - 120;
      const hoverBox = t.side === 'prev'
        ? { x1: 0, x2: 150, y1: y - 18, y2: y + 18 }
        : { x1: w - 150, x2: w, y1: y - 18, y2: y + 18 };
      if (px >= hoverBox.x1 && px <= hoverBox.x2 && py >= hoverBox.y1 && py <= hoverBox.y2) {
        return t;
      }
    }
    return null;
  }

  render(t) {
    const ctx = this.ctx;
    const w = this.canvas.width;
    const h = this.canvas.height;
    ctx.clearRect(0, 0, w, h);

    const hovered = this._pointer.inside ? this._hit(this._pointer.x, this._pointer.y) : null;

    const perSide = { prev: 0, next: 0 };
    const counts = {
      prev: this.threads.filter(t => t.side === 'prev').length,
      next: this.threads.filter(t => t.side === 'next').length
    };

    for (const thread of this.threads) {
      const i = perSide[thread.side]++;
      const slot = i - (counts[thread.side] - 1) / 2;
      const y = h / 2 + slot * 40;
      const x1 = thread.side === 'prev' ? 0   : w - 120;
      const x2 = thread.side === 'prev' ? 120 : w;

      const isHover = hovered && hovered.session === thread.session && hovered.side === thread.side;
      const opacity = (0.25 + thread.weight * 0.5) * (isHover ? 1.6 : 1.0);

      // Line
      ctx.strokeStyle = `rgba(185, 220, 255, ${Math.min(1, opacity)})`;
      ctx.lineWidth = isHover ? 1.4 : 1.0;
      ctx.beginPath();
      ctx.moveTo(x1, y);
      ctx.lineTo(x2, y);
      ctx.stroke();

      // Flowing light packets (three dots traversing the line)
      const nPackets = 3;
      for (let k = 0; k < nPackets; k++) {
        const phase = (t * 0.25 + k / nPackets) % 1;
        const pos = thread.side === 'prev'
          ? x1 + (x2 - x1) * (1 - phase)
          : x1 + (x2 - x1) * phase;
        const r = 2.0 + (isHover ? 0.8 : 0);
        const alpha = Math.sin(phase * Math.PI) * opacity;
        ctx.fillStyle = `rgba(220, 235, 255, ${Math.min(1, alpha)})`;
        ctx.beginPath();
        ctx.arc(pos, y, r, 0, Math.PI * 2);
        ctx.fill();
      }

      // Label
      ctx.fillStyle = `rgba(200, 220, 240, ${Math.min(1, opacity * 1.3)})`;
      ctx.font = '11px ui-monospace, "SF Mono", Menlo, monospace';
      ctx.textBaseline = 'middle';
      const arrow = thread.side === 'prev' ? '◄' : '►';
      const text = thread.side === 'prev'
        ? `${arrow} #${thread.session}`
        : `#${thread.session} ${arrow}`;
      ctx.textAlign = thread.side === 'prev' ? 'left' : 'right';
      const tx = thread.side === 'prev' ? 8 : w - 8;
      ctx.fillText(text, tx, y - 10);

      // Caption (smaller)
      ctx.fillStyle = `rgba(160, 180, 205, ${Math.min(1, opacity * 0.9)})`;
      ctx.font = '9.5px ui-sans-serif, -apple-system, sans-serif';
      ctx.fillText(thread.label, tx, y + 8);
    }
  }
}
