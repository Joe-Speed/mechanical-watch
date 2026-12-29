import gleam/float
import gleam/int
import gleam/list
import gleam/string

/// Angles are in radians and turn clockwise, because the y axis of an SVG
/// drawing points down.
pub const pi = 3.141592653589793

pub type Point {
  Point(x: Float, y: Float)
}

@external(javascript, "./geometry_ffi.mjs", "sin")
pub fn sin(angle: Float) -> Float

@external(javascript, "./geometry_ffi.mjs", "cos")
pub fn cos(angle: Float) -> Float

@external(javascript, "./geometry_ffi.mjs", "angleOf")
pub fn angle_of(x: Float, y: Float) -> Float

pub fn radians(degrees: Float) -> Float {
  degrees *. pi /. 180.0
}

pub fn degrees(radians: Float) -> Float {
  radians *. 180.0 /. pi
}

pub fn polar(from: Point, angle: Float, distance: Float) -> Point {
  Point(from.x +. distance *. cos(angle), from.y +. distance *. sin(angle))
}

pub fn mix(from: Float, to: Float, amount: Float) -> Float {
  from +. { to -. from } *. amount
}

/// Eases a value between 0 and 1, and holds it at either end.
pub fn smooth(value: Float) -> Float {
  let x = float.clamp(value, min: 0.0, max: 1.0)
  x *. x *. { 3.0 -. 2.0 *. x }
}

pub fn text(value: Float) -> String {
  value |> float.to_precision(2) |> float.to_string
}

/// The whole numbers from 0 up to, but not including, `count`.
pub fn indices(count: Int) -> List(Int) {
  list.repeat(Nil, count) |> list.index_map(fn(_, index) { index })
}

pub fn open_path(points: List(Point)) -> String {
  "M"
  <> points
  |> list.map(fn(point) { text(point.x) <> " " <> text(point.y) })
  |> string.join("L")
}

pub fn closed_path(points: List(Point)) -> String {
  open_path(points) <> "Z"
}

/// Points along a quadratic curve, without the first one.
pub fn curve(from: Point, control: Point, to: Point) -> List(Point) {
  use index <- list.map(indices(8))
  let along = int.to_float(index + 1) /. 8.0
  let halfway = fn(a: Point, b: Point) {
    Point(mix(a.x, b.x, along), mix(a.y, b.y, along))
  }
  halfway(halfway(from, control), halfway(control, to))
}

/// Moves a point drawn around the origin to a new place and angle.
pub fn placed(point: Point, at: Point, angle: Float) -> Point {
  Point(
    at.x +. point.x *. cos(angle) -. point.y *. sin(angle),
    at.y +. point.x *. sin(angle) +. point.y *. cos(angle),
  )
}

/// A spur gear centred on the origin, with its first tooth at angle zero.
pub fn gear(teeth: Int, pitch_radius: Float) -> String {
  let pitch = 2.0 *. pi /. int.to_float(teeth)
  let height = pitch_radius *. 2.0 /. int.to_float(teeth)
  let root = pitch_radius -. height
  let tip = pitch_radius +. height *. 0.8
  let origin = Point(0.0, 0.0)

  indices(teeth)
  |> list.flat_map(fn(index) {
    let middle = int.to_float(index) *. pitch
    [
      polar(origin, middle -. pitch *. 0.27, root),
      polar(origin, middle -. pitch *. 0.12, tip),
      polar(origin, middle +. pitch *. 0.12, tip),
      polar(origin, middle +. pitch *. 0.27, root),
    ]
  })
  |> closed_path
}

/// An escape wheel. Its teeth lean in the anticlockwise direction of travel.
pub fn escape_gear(teeth: Int, radius: Float) -> String {
  let pitch = 2.0 *. pi /. int.to_float(teeth)
  let origin = Point(0.0, 0.0)

  indices(teeth)
  |> list.flat_map(fn(index) {
    let tip = int.to_float(index) *. pitch
    [
      polar(origin, tip +. pitch *. 0.3, radius *. 0.72),
      polar(origin, tip, radius),
      polar(origin, tip +. pitch *. 0.18, radius *. 1.04),
      polar(origin, tip +. pitch *. 0.55, radius *. 0.72),
    ]
  })
  |> closed_path
}

/// A spiral whose inner end sits at `inner_angle` and whose outer end is fixed
/// at angle zero, `turns` full turns away when `inner_angle` is zero.
pub fn spiral(
  inner: Float,
  outer: Float,
  turns: Int,
  inner_angle: Float,
) -> String {
  let samples = turns * 28
  let outer_angle = int.to_float(turns) *. 2.0 *. pi

  indices(samples + 1)
  |> list.map(fn(index) {
    let along = int.to_float(index) /. int.to_float(samples)
    polar(
      Point(0.0, 0.0),
      mix(inner_angle, outer_angle, along),
      mix(inner, outer, along),
    )
  })
  |> open_path
}
