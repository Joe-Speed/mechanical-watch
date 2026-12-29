import gleam/int
import gleam/list
import maths/geometry
import watch/parts

pub fn parts_are_numbered_in_order_of_removal_test() {
  assert list.map(parts.removal_order, parts.number)
    == list.map(geometry.indices(17), int.add(_, 1))
}

pub fn only_the_mainplate_is_not_removed_test() {
  assert parts.steps == list.length(parts.removal_order) - 1
  assert list.last(parts.removal_order) == Ok(parts.Mainplate)
}
