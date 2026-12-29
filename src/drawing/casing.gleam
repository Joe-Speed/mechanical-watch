import drawing/shapes.{
  type Piece, Angular, Layer, Rod, Round, Wall, around, circle, fixed, line,
  origin, path, slab,
}
import gleam/list
import maths/geometry.{type Point, Point, closed_path, polar}
import watch/parts.{type Winding, Automatic, Manual}

pub fn case_back() -> List(Piece(message)) {
  slab(Round(origin, 162.0), 4.0, {
    use <- fixed("case-back")
    [
      circle("body", origin, 162.0),
      circle("fine", origin, 150.0),
      circle("fine", origin, 118.0),
      ..around(6, fn(angle) {
        line("line", polar(origin, angle, 150.0), polar(origin, angle, 162.0))
      })
    ]
  })
}

const case_ring =
  "M168 0 A168 168 0 1 0 -168 0 A168 168 0 1 0 168 0 Z M150 0 A150 150 0 1 0 -150 0 A150 150 0 1 0 150 0 Z"

/// The rotor makes an automatic watch thicker.
fn case_depth(winding: Winding) -> Float {
  case winding {
    Manual -> 92.0
    Automatic -> 107.0
  }
}

pub fn watch_case(winding: Winding) -> List(Piece(message)) {
  let back = 0.0 -. case_depth(winding)
  let ring = {
    use <- fixed("case")
    [
      path("body ring", case_ring),
      circle("fine", origin, 163.0),
      circle("fine", origin, 155.0),
    ]
  }
  list.flatten([
    [Layer(back, [ring]), Wall("edge", Round(origin, 150.0), back, 0.0)],
    list.flat_map(lugs(), lug),
    [Wall("edge", Round(origin, 168.0), back, 0.0), Layer(0.0, [ring])],
  ])
}

/// A lug is set towards the back of the case, where the strap meets the wrist.
fn lug(corners: List(Point)) -> List(Piece(message)) {
  let face = path("body", closed_path(corners))
  [
    Layer(-76.0, [face]),
    Wall("body", Angular(corners), -76.0, -36.0),
    Layer(-36.0, [face]),
  ]
}

fn lugs() -> List(List(Point)) {
  let top_left = [
    Point(-88.0, -143.0),
    Point(-82.0, -200.0),
    Point(-62.0, -200.0),
    Point(-58.0, -157.0),
  ]
  let across = list.map(_, fn(p: Point) { Point(0.0 -. p.x, p.y) })
  let down = list.map(_, fn(p: Point) { Point(p.x, 0.0 -. p.y) })
  // A mirror image runs anticlockwise, so it is reversed.
  [
    top_left,
    list.reverse(across(top_left)),
    list.reverse(down(top_left)),
    down(across(top_left)),
  ]
}

pub fn crystal() -> List(Piece(message)) {
  let face = {
    use <- fixed("crystal")
    [
      circle("glass", origin, 149.0),
      circle("fine", origin, 143.0),
      line("fine glare", Point(-96.0, -52.0), Point(-52.0, -96.0)),
      line("fine glare", Point(-92.0, -34.0), Point(-34.0, -92.0)),
    ]
  }
  [
    Layer(-4.0, [face]),
    Wall("glass", Round(origin, 149.0), -4.0, 0.0),
    Layer(0.0, [face]),
  ]
}

pub fn stem() -> List(Piece(message)) {
  [
    Rod(from: 96.0, to: 104.0, radius: 3.0, grooves: 0),
    Rod(from: 104.0, to: 118.0, radius: 5.0, grooves: 10),
    Rod(from: 118.0, to: 174.0, radius: 3.0, grooves: 0),
    Rod(from: 174.0, to: 194.0, radius: 14.0, grooves: 24),
  ]
}
