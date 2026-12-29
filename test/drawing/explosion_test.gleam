import drawing/explosion.{Disassembly}
import gleam/float
import gleam/int
import gleam/list
import watch/parts.{Automatic, Case, CaseBack, Manual}

pub fn separated_parts_are_painted_from_far_to_near_test() {
  use winding <- list.each([Manual, Automatic])
  let separated = Disassembly(winding, int.to_float(parts.steps(winding)))
  let from_front = explosion.painting_order(separated, True)
  let depths = list.map(from_front, explosion.depth(_, separated))
  assert list.sort(depths, float.compare) == depths
  assert explosion.painting_order(separated, False) == list.reverse(from_front)
}

pub fn the_case_encloses_the_assembled_watch_from_behind_test() {
  use winding <- list.each([Manual, Automatic])
  let order = explosion.painting_order(Disassembly(winding, 0.0), False)
  assert list.length(order) == list.length(parts.removal_order(winding))
  assert list.reverse(order) |> list.take(2) == [CaseBack, Case]
}

pub fn parts_are_in_place_until_their_step_test() {
  assert explosion.removed(parts.Dial, Disassembly(Manual, 5.0)) == 0.0
  assert explosion.removed(parts.Dial, Disassembly(Manual, 6.0)) == 1.0
  assert explosion.removed(parts.Dial, Disassembly(Automatic, 8.0)) == 0.0
  assert explosion.removed(parts.Mainplate, Disassembly(Manual, 16.0)) == 0.0
}
