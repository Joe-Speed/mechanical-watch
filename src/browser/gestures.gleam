/// Reports gestures on the first element that matches the selector.
/// `on_turn` receives a distance dragged on the screen, and
/// `on_move` receives a distance on the drawing, both across and down.
/// `on_zoom` receives a factor and the point that should stay in place.
@external(javascript, "./gestures_ffi.mjs", "onGesture")
pub fn on_gesture(
  selector: String,
  on_turn: fn(Float, Float) -> Nil,
  on_move: fn(Float, Float) -> Nil,
  on_zoom: fn(Float, Float, Float) -> Nil,
) -> Nil
