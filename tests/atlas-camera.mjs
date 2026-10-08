import assert from 'node:assert/strict';
import { createCamera } from '../dashboard/src/atlas/camera.js';

for (const motionOK of [true, false]) {
  const cam = createCamera({ motionOK });
  cam.setView(0, 0, 2);
  cam.beginDrag();
  cam.panBy(30, 12);
  assert.equal(cam.cx, -15);
  assert.equal(cam.cy, -6);
  // Animation frames between pointer events must not add a second pan.
  for (let i = 0; i < 10; i++) assert.equal(cam.tick(performance.now()), false);
  assert.equal(cam.cx, -15);
  assert.equal(cam.cy, -6);
  assert.equal(cam.isAnimating(), false);
  cam.releaseWithInertia();
  assert.equal(cam.isAnimating(), motionOK);
  assert.equal(cam.tick(performance.now()), motionOK);
  if (motionOK) assert(cam.cx < -15);
  cam.stop();
  assert.equal(cam.isAnimating(), false);
}
console.log('PASS: pointer displacement is exact during drag; inertia begins at release and respects reduced motion');
