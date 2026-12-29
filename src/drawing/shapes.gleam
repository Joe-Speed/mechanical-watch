import gleam/int
import gleam/list
import lustre/attribute.{type Attribute, attribute, class}
import lustre/element.{type Element}
import lustre/element/svg
import maths/geometry.{
  type Point, Point, degrees, indices, open_path, pi, polar, text,
}
import watch/train.{type Gear}

/// A part is built from pieces, listed from the furthest to the nearest when
/// the dial faces the reader. Depths are measured from the front of the part.
pub type Piece(message) {
  Layer(depth: Float, content: List(Element(message)))
  Wall(style: String, outline: Outline, from: Float, to: Float)
  /// Rods point away from the centre of the watch, towards the crown.
  Rod(from: Float, to: Float, radius: Float, grooves: Int)
}

pub type Outline {
  Round(centre: Point, radius: Float)
  Angular(corners: List(Point))
}

/// A solid part with the same drawing on its front and its back.
pub fn slab(
  outline: Outline,
  thickness: Float,
  face: Element(message),
) -> List(Piece(message)) {
  let back = 0.0 -. thickness
  [Layer(back, [face]), Wall("body", outline, back, 0.0), Layer(0.0, [face])]
}

/// Every shape takes its style first, which is a class in style.css. The classes
/// `line` and `edge` have no rules there because they keep the default stroke.
pub const origin = Point(0.0, 0.0)

pub fn circle(style: String, at: Point, radius: Float) -> Element(message) {
  svg.circle([
    class(style),
    number("cx", at.x),
    number("cy", at.y),
    number("r", radius),
  ])
}

pub fn path(style: String, data: String) -> Element(message) {
  svg.path([class(style), attribute("d", data)])
}

pub fn line(style: String, from: Point, to: Point) -> Element(message) {
  path(style, open_path([from, to]))
}

/// Places shapes drawn around the origin at a point, turned by an angle.
pub fn turned(
  at: Point,
  angle: Float,
  shapes: List(Element(message)),
) -> Element(message) {
  svg.g(
    [
      attribute(
        "transform",
        "translate("
          <> text(at.x)
          <> " "
          <> text(at.y)
          <> ") rotate("
          <> text(degrees(angle))
          <> ")",
      ),
    ],
    shapes,
  )
}

/// Shapes that never change are built once and then reused on every frame.
pub fn fixed(
  name: String,
  shapes: fn() -> List(Element(message)),
) -> Element(message) {
  element.memo([element.ref(name)], fn() { svg.g([], shapes()) })
}

pub fn gear_outline(gear: Gear) -> String {
  geometry.gear(gear.teeth, train.pitch_radius(gear))
}

pub fn around(
  count: Int,
  shape: fn(Float) -> Element(message),
) -> List(Element(message)) {
  use index <- list.map(indices(count))
  shape(2.0 *. pi *. int.to_float(index) /. int.to_float(count))
}

pub fn moved(piece: Piece(message), by: Float) -> Piece(message) {
  case piece {
    Layer(depth:, content:) -> Layer(depth +. by, content)
    Wall(style:, outline:, from:, to:) ->
      Wall(style, outline, from +. by, to +. by)
    Rod(..) -> piece
  }
}

pub fn screw(at: Point) -> Element(message) {
  svg.g([], [
    circle("body", at, 5.0),
    line("fine", polar(at, 0.7, 5.0), polar(at, 0.7 +. pi, 5.0)),
  ])
}

pub fn jewel(at: Point) -> Element(message) {
  svg.g([], [circle("body", at, 5.0), circle("fine", at, 1.8)])
}

fn number(name: String, value: Float) -> Attribute(message) {
  attribute(name, text(value))
}
