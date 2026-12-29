pub type Speed {
  Paused
  Slow
  RealTime
}

const slow_rate = 0.1

/// Real time follows the clock of the computer. The other speeds continue from
/// whatever time the watch already shows.
pub fn advance(
  shown: Float,
  speed: Speed,
  elapsed: Float,
  local_time: Float,
) -> Float {
  case speed {
    Paused -> shown
    Slow -> shown +. elapsed *. slow_rate
    RealTime -> local_time
  }
}
