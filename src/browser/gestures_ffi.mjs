const DRAG_THRESHOLD = 4;
const LARGEST_WHEEL_STEP = 30;
const WHEEL_SENSITIVITY = 0.01;
const ARROW_KEY_STEP = 20;

const midpoint = (points) => ({
  x: points.reduce((sum, point) => sum + point.x, 0) / points.length,
  y: points.reduce((sum, point) => sum + point.y, 0) / points.length,
});

const spread = ([a, b]) => (b ? Math.hypot(a.x - b.x, a.y - b.y) : 0);

export const onGesture = (selector, onTurn, onMove, onZoom) => {
  const stage = document.querySelector(selector);
  if (!stage) throw new Error(`No element matches ${selector}`);

  const isZoomed = () => stage.classList.contains("zoomed");

  const moveBy = (x, y) => {
    const scale = stage.getScreenCTM().a;
    onMove(x / scale, y / scale);
  };

  const zoomAt = (factor, x, y) => {
    const point = new DOMPoint(x, y).matrixTransform(
      stage.getScreenCTM().inverse(),
    );
    onZoom(factor, point.x, point.y);
  };

  listenForPointers(stage, onTurn, moveBy, zoomAt);
  listenForWheel(stage, isZoomed, moveBy, zoomAt);
  listenForArrowKeys(stage, onTurn);
};

// One finger or the mouse turns the watch. Two fingers, or the mouse with Shift
// held down, move the drawing.
const listenForPointers = (stage, onTurn, moveBy, zoomAt) => {
  const pointers = new Map();
  let pressedAt = null;
  let dragging = false;

  stage.addEventListener("pointerdown", (event) => {
    if (event.button !== 0) return;
    if (pointers.size === 0) {
      dragging = false;
      pressedAt = { x: event.clientX, y: event.clientY };
    }
    if (pointers.size < 2) {
      pointers.set(event.pointerId, { x: event.clientX, y: event.clientY });
    }
  });

  stage.addEventListener("pointermove", (event) => {
    if (!pointers.has(event.pointerId)) return;
    const next = { x: event.clientX, y: event.clientY };
    if (!dragging) {
      const distance = spread([pressedAt, next]);
      if (pointers.size < 2 && distance < DRAG_THRESHOLD) return;
      dragging = true;
    }
    // Capture keeps the drag going when the pointer leaves the drawing.
    stage.setPointerCapture(event.pointerId);

    const before = [...pointers.values()];
    pointers.set(event.pointerId, next);
    const after = [...pointers.values()];
    const from = midpoint(before);
    const to = midpoint(after);
    if (spread(before) > 0 && spread(after) > 0) {
      zoomAt(spread(after) / spread(before), from.x, from.y);
    }
    const act = pointers.size > 1 || event.shiftKey ? moveBy : onTurn;
    act(to.x - from.x, to.y - from.y);
  });

  const release = (event) => pointers.delete(event.pointerId);
  // A press that never became a drag has no capture, so it can end elsewhere.
  window.addEventListener("pointerup", release);
  window.addEventListener("pointercancel", release);

  // The end of a drag must not select the part under the pointer.
  stage.addEventListener(
    "click",
    (event) => {
      if (dragging) event.stopPropagation();
    },
    { capture: true },
  );

  listenForSafariPinch(stage, pointers, zoomAt);
};

// Safari on a Mac reports a trackpad pinch with its own events. Safari on a
// phone sends them as well as pointer events, so they are ignored there.
const listenForSafariPinch = (stage, pointers, zoomAt) => {
  let scale = 1;
  stage.addEventListener("gesturestart", (event) => {
    event.preventDefault();
    scale = 1;
  });
  stage.addEventListener("gesturechange", (event) => {
    event.preventDefault();
    if (pointers.size === 0) {
      zoomAt(event.scale / scale, event.clientX, event.clientY);
    }
    scale = event.scale;
  });
};

// Other browsers report a trackpad pinch as a wheel event with Ctrl held down.
// An ordinary scroll moves the drawing once it is zoomed in, and otherwise
// scrolls the page.
const listenForWheel = (stage, isZoomed, moveBy, zoomAt) => {
  const onWheel = (event) => {
    const pinching = event.ctrlKey || event.metaKey;
    if (!pinching && !isZoomed()) return;
    event.preventDefault();
    if (pinching) {
      const step = Math.max(
        -LARGEST_WHEEL_STEP,
        Math.min(LARGEST_WHEEL_STEP, event.deltaY),
      );
      zoomAt(Math.exp(-step * WHEEL_SENSITIVITY), event.clientX, event.clientY);
    } else {
      moveBy(-event.deltaX, -event.deltaY);
    }
  };
  stage.addEventListener("wheel", onWheel, { passive: false });
};

const listenForArrowKeys = (stage, onTurn) => {
  const steps = {
    ArrowLeft: [-ARROW_KEY_STEP, 0],
    ArrowRight: [ARROW_KEY_STEP, 0],
    ArrowUp: [0, -ARROW_KEY_STEP],
    ArrowDown: [0, ARROW_KEY_STEP],
  };
  stage.addEventListener("keydown", (event) => {
    const step = steps[event.key];
    if (!step) return;
    event.preventDefault();
    onTurn(...step);
  });
};
