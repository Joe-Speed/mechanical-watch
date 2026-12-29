import gleam/float
import maths/geometry.{type Point, Point, text}
import maths/rotation.{type Rotation, Vector, dot}

/// The explosion axis runs across a wide screen and up a tall one.
pub type Format {
  Wide
  Tall
}

pub type Sheet {
  Sheet(width: Float, height: Float)
}

pub type Camera {
  Camera(rotation: Rotation, scale: Float, origin: Point)
}

/// The distance from the axis to the tip of a lug, with a small margin.
const reach = 212.0

const border = 8.0

pub fn sheet(format: Format) -> Sheet {
  case format {
    Wide -> Sheet(1320.0, 560.0)
    Tall -> Sheet(600.0, 1100.0)
  }
}

/// The rotation before the reader turns the watch. `amount` runs from 0, facing
/// the dial, to 1, seen almost from the side.
pub fn starting_rotation(format: Format, amount: Float) -> Rotation {
  let #(across, down) = case format {
    Wide -> #(1.17, -0.2)
    Tall -> #(0.16, -1.14)
  }
  rotation.turn(rotation.facing, across *. amount, down *. amount)
}

/// Chooses the largest scale at which the whole watch fits on the sheet.
/// `middle` is the depth at its centre and `length` is its extent in depth.
pub fn camera(
  sheet: Sheet,
  rotation: Rotation,
  middle: Float,
  length: Float,
) -> Camera {
  let width = extent(rotation.right.z, length)
  let height = extent(rotation.down.z, length)
  let scale =
    float.min(
      { sheet.width -. 2.0 *. border } /. width,
      { sheet.height -. 2.0 *. border } /. height,
    )
  let centred =
    project(
      Camera(rotation:, scale:, origin: Point(0.0, 0.0)),
      Point(0.0, 0.0),
      middle,
    )
  let origin =
    Point(sheet.width /. 2.0 -. centred.x, sheet.height /. 2.0 -. centred.y)
  Camera(rotation:, scale:, origin:)
}

/// The size on screen, in one direction, of a cylinder that encloses the watch.
/// `axis_share` is how much of the axis lies in that direction.
fn extent(axis_share: Float, length: Float) -> Float {
  let across = float.max(0.0, 1.0 -. axis_share *. axis_share)
  let assert Ok(disc_share) = float.square_root(across)
  float.absolute_value(axis_share) *. length +. 2.0 *. reach *. disc_share
}

/// There is no perspective, as in a technical drawing, so distant parts are not
/// drawn smaller.
pub fn project(camera: Camera, point: Point, depth: Float) -> Point {
  let place = Vector(point.x, point.y, depth)
  Point(
    camera.origin.x +. dot(camera.rotation.right, place) *. camera.scale,
    camera.origin.y +. dot(camera.rotation.down, place) *. camera.scale,
  )
}

/// The SVG transform that places a flat drawing at the given depth.
pub fn plane(camera: Camera, depth: Float) -> String {
  let Camera(rotation:, scale:, ..) = camera
  let origin = project(camera, Point(0.0, 0.0), depth)
  "matrix("
  <> exact(rotation.right.x *. scale)
  <> " "
  <> exact(rotation.down.x *. scale)
  <> " "
  <> exact(rotation.right.y *. scale)
  <> " "
  <> exact(rotation.down.y *. scale)
  <> " "
  <> text(origin.x)
  <> " "
  <> text(origin.y)
  <> ")"
}

@external(javascript, "./projection_ffi.mjs", "exact")
fn exact(value: Float) -> String
