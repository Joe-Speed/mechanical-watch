import gleam/option.{None}
import gleeunit
import mechanical_watch.{Journey}

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn a_journey_ends_exactly_at_its_step_test() {
  assert mechanical_watch.continue(Journey(1.0, 3.0, 0.0), 60.0) == #(3.0, None)
  assert mechanical_watch.continue(Journey(3.0, 1.0, 0.9), 60.0) == #(1.0, None)
}

pub fn a_journey_starts_gently_test() {
  let #(progress, journey) =
    mechanical_watch.continue(Journey(0.0, 16.0, 0.0), 0.05)
  assert progress >. 0.0 && progress <. 0.1
  assert journey != None
}
