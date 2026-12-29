import gleam/float
import gleam/list
import maths/geometry.{pi}
import maths/rotation.{type Rotation, type Vector, Vector, dot, facing}

fn same(a: Vector, b: Vector) -> Bool {
  let difference = Vector(a.x -. b.x, a.y -. b.y, a.z -. b.z)
  dot(difference, difference) <. 0.000001
}

pub fn a_drag_to_the_right_moves_the_front_to_the_right_test() {
  let turned = rotation.turn(facing, 0.5, 0.0)
  assert turned.right.z >. 0.0
  assert float.absolute_value(turned.down.z) <. 0.0001
}

pub fn a_drag_down_moves_the_front_down_test() {
  assert rotation.turn(facing, 0.0, 0.5).down.z >. 0.0
}

pub fn half_a_turn_shows_the_back_test() {
  assert same(rotation.turn(facing, pi, 0.0).towards, Vector(0.0, 0.0, -1.0))
}

pub fn directions_stay_at_right_angles_test() {
  let turned = facing |> rotation.turn(0.7, -1.9) |> rotation.turn(2.0, 0.4)
  assert float.absolute_value(dot(turned.right, turned.down)) <. 0.0001
  assert float.absolute_value(dot(turned.down, turned.towards)) <. 0.0001
  assert float.loosely_equals(
    dot(turned.right, turned.right),
    1.0,
    tolerating: 0.0001,
  )
}

pub fn turning_later_matches_combining_rotations_test() {
  let start = rotation.turn(facing, 0.3, 0.2)
  let drag = rotation.turn(facing, -0.8, 1.1)
  assert same(
    rotation.then(start, drag).right,
    rotation.turn(start, -0.8, 1.1).right,
  )
}

pub fn a_share_of_a_rotation_test() {
  use turned <- list.each([
    rotation.turn(facing, 0.9, -0.7),
    rotation.turn(facing, 3.0, 0.4),
    rotation.turn(facing, pi, 0.0),
    rotation.turn(facing, 0.0, pi),
    facing,
  ])
  let half = rotation.share(turned, 0.5)
  assert matches(rotation.share(turned, 1.0), turned)
  assert matches(rotation.share(turned, 0.0), facing)
  assert matches(rotation.then(half, half), turned)
}

fn matches(a: Rotation, b: Rotation) -> Bool {
  same(a.right, b.right) && same(a.down, b.down) && same(a.towards, b.towards)
}
