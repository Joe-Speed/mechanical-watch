import gleam/option.{None, Some}
import gleeunit
import mechanical_watch

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn animation_stops_at_its_destination_test() {
  assert mechanical_watch.approach(1.0, Some(3.0), 0.5) == #(1.5, Some(3.0))
  assert mechanical_watch.approach(3.0, Some(1.0), 0.5) == #(2.5, Some(1.0))
  assert mechanical_watch.approach(2.9, Some(3.0), 0.5) == #(3.0, None)
  assert mechanical_watch.approach(2.0, None, 0.5) == #(2.0, None)
}
