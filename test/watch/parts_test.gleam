import gleam/list
import watch/parts.{Automatic, Manual}

pub fn an_automatic_watch_adds_three_parts_test() {
  let manual = parts.removal_order(Manual)
  let added =
    list.filter(parts.removal_order(Automatic), fn(part) {
      !list.contains(manual, part)
    })
  assert added == [parts.Rotor, parts.AutomaticBridge, parts.WindingWheels]
  assert parts.steps(Manual) == 16
  assert parts.steps(Automatic) == 19
}

pub fn only_the_mainplate_is_not_removed_test() {
  use winding <- list.each([Manual, Automatic])
  assert list.last(parts.removal_order(winding)) == Ok(parts.Mainplate)
  assert parts.number(parts.Mainplate, winding) == parts.steps(winding) + 1
}

pub fn numbers_match_steps_test() {
  use winding <- list.each([Manual, Automatic])
  assert parts.at_step(0, winding) == Error(Nil)
  use part <- list.each(parts.removal_order(winding))
  assert parts.at_step(parts.number(part, winding), winding) == Ok(part)
}

pub fn changing_the_winding_keeps_the_same_parts_removed_test() {
  assert parts.convert_progress(0.0, Automatic) == 0.0
  assert parts.convert_progress(1.0, Automatic) == 1.0
  assert parts.convert_progress(16.0, Automatic) == 19.0
  assert parts.convert_progress(19.0, Manual) == 16.0
  assert parts.convert_progress(2.5, Manual) == 1.0
}
