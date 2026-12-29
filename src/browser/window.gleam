/// Calls back once, before the next repaint, with the time in seconds since the
/// page opened and the local time in seconds since midnight.
@external(javascript, "./window_ffi.mjs", "onNextFrame")
pub fn on_next_frame(callback: fn(Float, Float) -> Nil) -> Nil

/// Calls back with True whenever the window becomes narrow, and with False
/// whenever it becomes wide.
@external(javascript, "./window_ffi.mjs", "onNarrowChange")
pub fn on_narrow_change(callback: fn(Bool) -> Nil) -> Nil

@external(javascript, "./window_ffi.mjs", "isNarrow")
pub fn is_narrow() -> Bool

@external(javascript, "./window_ffi.mjs", "prefersReducedMotion")
pub fn prefers_reduced_motion() -> Bool

@external(javascript, "./window_ffi.mjs", "localTime")
pub fn local_time() -> Float
