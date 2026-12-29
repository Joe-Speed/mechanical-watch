import drawing/shapes.{type Outline, Angular, Round}
import gleam/float
import gleam/int
import gleam/list
import gleam/string
import lustre/attribute.{attribute, class}
import lustre/element.{type Element}
import lustre/element/svg
import maths/geometry.{type Point, Point, closed_path, indices, open_path, pi}
import maths/projection.{type Camera, project}

/// Two edges that meet at a sharper angle than this show a line between them.
const smooth_corner = 0.9

/// Only the outline that the reader would see is drawn, so it is worked out
/// again whenever the watch turns.
pub fn wall(
  style: String,
  outline: Outline,
  from: Float,
  to: Float,
  camera: Camera,
) -> Element(message) {
  let side = fn(a, b) {
    closed_path([
      project(camera, a, from),
      project(camera, a, to),
      project(camera, b, to),
      project(camera, b, from),
    ])
  }
  let edge = fn(at) {
    open_path([project(camera, at, from), project(camera, at, to)])
  }
  let #(sides, edges) = case outline {
    Round(centre:, radius:) -> round_side(centre, radius, camera)
    Angular(corners:) -> angular_sides(corners, camera)
  }
  drawn(
    style,
    list.map(sides, fn(pair) { side(pair.0, pair.1) }),
    list.map(edges, edge),
  )
}

/// A cylinder shows one side, between the two points where the line of sight
/// only just touches it.
fn round_side(
  centre: Point,
  radius: Float,
  camera: Camera,
) -> #(List(#(Point, Point)), List(Point)) {
  let sight = camera.rotation.towards
  case across(sight.x, sight.y, radius) {
    Error(Nil) -> #([], [])
    Ok(offset) -> {
      let a = Point(centre.x +. offset.x, centre.y +. offset.y)
      let b = Point(centre.x -. offset.x, centre.y -. offset.y)
      #([#(a, b)], [a, b])
    }
  }
}

/// A step of the given length at right angles to a direction. There is no
/// answer when the reader looks straight along the axis.
fn across(x: Float, y: Float, length: Float) -> Result(Point, Nil) {
  case float.square_root(x *. x +. y *. y) {
    Ok(size) if size >. 0.01 ->
      Ok(Point(0.0 -. y *. length /. size, x *. length /. size))
    _ -> Error(Nil)
  }
}

type Edge {
  Edge(from: Point, to: Point, normal: Point, visible: Bool)
}

fn angular_sides(
  corners: List(Point),
  camera: Camera,
) -> #(List(#(Point, Point)), List(Point)) {
  let edges = edges(corners, camera)
  let sides =
    edges
    |> list.filter(fn(edge) { edge.visible })
    |> list.map(fn(edge) { #(edge.from, edge.to) })
  let lines =
    list.zip(edges, rotate_left(edges))
    |> list.filter(fn(pair) { shows_line(pair.0, pair.1) })
    |> list.map(fn(pair) { { pair.0 }.to })
  #(sides, lines)
}

fn edges(corners: List(Point), camera: Camera) -> List(Edge) {
  let sight = camera.rotation.towards
  use #(from, to) <- list.map(list.zip(corners, rotate_left(corners)))
  let normal = outward_normal(from, to)
  let visible = normal.x *. sight.x +. normal.y *. sight.y >. 0.0
  Edge(from:, to:, normal:, visible:)
}

/// The corners of every outline are listed clockwise as seen from the front.
fn outward_normal(from: Point, to: Point) -> Point {
  let x = to.x -. from.x
  let y = to.y -. from.y
  let assert Ok(length) = float.square_root(x *. x +. y *. y)
  Point(y /. length, 0.0 -. x /. length)
}

fn shows_line(a: Edge, b: Edge) -> Bool {
  let alignment = a.normal.x *. b.normal.x +. a.normal.y *. b.normal.y
  a.visible != b.visible || a.visible && alignment <. smooth_corner
}

fn rotate_left(items: List(a)) -> List(a) {
  case items {
    [] -> []
    [first, ..rest] -> list.append(rest, [first])
  }
}

pub fn rod(
  from: Float,
  to: Float,
  radius: Float,
  grooves: Int,
  depth: Float,
  camera: Camera,
) -> Element(message) {
  let sight = camera.rotation.towards
  let at = fn(x, y, z) { project(camera, Point(x, y), depth +. z) }
  let along = fn(y, z) { [at(from, y, z), at(to, y, z)] }

  let #(sides, outline) = case across(sight.y, sight.z, radius) {
    Error(Nil) -> #([], [])
    Ok(Point(y, z)) -> {
      let a = along(y, z)
      let b = along(0.0 -. y, 0.0 -. z)
      #([closed_path(list.append(a, list.reverse(b)))], [
        open_path(a),
        open_path(b),
      ])
    }
  }
  let groove_lines =
    circle_angles(grooves)
    |> list.map(fn(angle) {
      Point(radius *. geometry.cos(angle), radius *. geometry.sin(angle))
    })
    |> list.filter(fn(p) { p.x *. sight.y +. p.y *. sight.z >. 0.0 })
    |> list.map(fn(p) { open_path(along(p.x, p.y)) })
  let near = case sight.x >=. 0.0 {
    True -> to
    False -> from
  }
  let end =
    circle_angles(32)
    |> list.map(fn(angle) {
      at(near, radius *. geometry.cos(angle), radius *. geometry.sin(angle))
    })
    |> closed_path

  svg.g([], [
    drawn("body", sides, outline),
    svg.path([class("fine"), attribute("d", string.concat(groove_lines))]),
    svg.path([class("body"), attribute("d", end)]),
  ])
}

fn circle_angles(count: Int) -> List(Float) {
  use index <- list.map(indices(count))
  2.0 *. pi *. int.to_float(index) /. int.to_float(count)
}

fn drawn(
  style: String,
  sides: List(String),
  edges: List(String),
) -> Element(message) {
  svg.g([], [
    svg.path([class(style <> " side"), attribute("d", string.concat(sides))]),
    svg.path([class("line"), attribute("d", string.concat(edges))]),
  ])
}
