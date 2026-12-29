import drawing/explosion
import gleam/float
import gleam/list
import watch/parts.{Case, CaseBack}

pub fn separated_parts_are_painted_from_far_to_near_test() {
  let depths =
    explosion.painting_order(16.0, True)
    |> list.map(explosion.depth(_, 16.0))
  assert list.sort(depths, float.compare) == depths
  assert explosion.painting_order(16.0, False)
    == list.reverse(explosion.painting_order(16.0, True))
}

pub fn the_case_encloses_the_assembled_watch_from_behind_test() {
  let order = explosion.painting_order(0.0, False)
  assert list.length(order) == list.length(parts.removal_order)
  assert list.reverse(order) |> list.take(2) == [CaseBack, Case]
}

pub fn parts_are_in_place_until_their_step_test() {
  assert explosion.removed(parts.Dial, 5.0) == 0.0
  assert explosion.removed(parts.Dial, 6.0) == 1.0
  assert explosion.removed(parts.Mainplate, 16.0) == 0.0
}
