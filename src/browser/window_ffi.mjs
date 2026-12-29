const narrow = () => window.matchMedia("(max-width: 760px)");

export const localTime = () => {
  const now = new Date();
  return (
    now.getHours() * 3600 +
    now.getMinutes() * 60 +
    now.getSeconds() +
    now.getMilliseconds() / 1000
  );
};

export const onNextFrame = (callback) => {
  requestAnimationFrame((stamp) => callback(stamp / 1000, localTime()));
};

export const isNarrow = () => narrow().matches;

export const onNarrowChange = (callback) => {
  narrow().addEventListener("change", (event) => callback(event.matches));
};

export const prefersReducedMotion = () =>
  window.matchMedia("(prefers-reduced-motion: reduce)").matches;
