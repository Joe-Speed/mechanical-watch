import drawing/shapes.{
  type Piece, Angular, Layer, Round, Wall, around, circle, fixed, gear_outline,
  jewel, line, origin, path, screw, slab, turned,
}
import gleam/int
import gleam/list
import lustre/element.{type Element}
import lustre/element/svg
import maths/geometry.{
  type Point, Point, closed_path, curve, indices, pi, polar, radians,
}
import watch/train.{type Gear, type Layout, type Motion, pitch_radius}

const plate_radius = 150.0

/// The base plate, with a jewel for each pivot. Dashed circles mark the
/// recesses for the barrel and the balance.
pub fn mainplate(places: Layout) -> List(Piece(message)) {
  slab(Round(origin, plate_radius), 10.0, {
    use <- fixed("mainplate")
    [
      circle("body", origin, plate_radius),
      circle("fine", origin, plate_radius -. 5.0),
      circle("hidden", places.barrel, 57.0),
      circle("hidden", places.balance, 40.0),
      path("line", "M96 -6 H150 M96 6 H150 M96 -6 V6"),
      jewel(places.barrel),
      jewel(places.centre),
      jewel(places.third),
      jewel(places.fourth),
      jewel(places.escape),
      jewel(places.pallet),
      jewel(places.balance),
      screw(Point(118.0, 62.0)),
      screw(Point(-62.0, -112.0)),
      screw(Point(50.0, 122.0)),
      screw(Point(-124.0, -28.0)),
    ]
  })
}

/// The corners of the bridge, clockwise. It follows the edge of the movement
/// and is cut away on one side to leave room for the balance.
fn bridge_corners() -> List(Point) {
  let rim =
    list.map(indices(46), fn(index) {
      polar(origin, radians(-159.0 +. 6.0 *. int.to_float(index)), 147.0)
    })
  let start = Point(-54.6, 136.4)
  let a = Point(-48.0, 96.0)
  let b = Point(-34.0, 52.0)
  let c = Point(-84.0, 0.0)
  list.flatten([
    rim,
    curve(start, Point(-62.0, 112.0), a),
    curve(a, Point(-30.0, 78.0), b),
    curve(b, Point(-40.0, 6.0), c),
    curve(c, Point(-122.0, -4.0), Point(-137.0, -51.0)),
  ])
}

pub fn train_bridge(places: Layout) -> List(Piece(message)) {
  let corners = bridge_corners()
  slab(Angular(corners), 6.0, {
    use <- fixed("train-bridge")
    [
      path("body", closed_path(corners)),
      circle("fine", places.barrel, 22.0),
      jewel(places.barrel),
      jewel(places.centre),
      jewel(places.third),
      jewel(places.fourth),
      jewel(places.escape),
      screw(Point(112.0, 66.0)),
      screw(Point(-104.0, -62.0)),
      screw(Point(40.0, 126.0)),
      screw(Point(112.0, -70.0)),
    ]
  })
}

pub fn barrel(places: Layout, motion: Motion) -> List(Piece(message)) {
  let radius = pitch_radius(train.barrel)
  let drum = radius -. 5.0
  let lid =
    turned(places.barrel, motion.barrel, [
      fixed("barrel-lid", fn() {
        [circle("body", origin, drum), circle("fine", origin, 8.0)]
      }),
    ])
  let teeth =
    turned(places.barrel, motion.barrel, [
      fixed("barrel", fn() {
        [
          path("body", gear_outline(train.barrel)),
          circle("line", origin, radius -. 6.0),
          path("fine", geometry.spiral(9.0, radius -. 8.0, 9, 0.0)),
          circle("body", origin, 8.0),
          path("line", "M-3 -3 H3 V3 H-3 Z"),
        ]
      }),
    ])
  [
    Layer(-12.0, [lid]),
    Wall("body", Round(places.barrel, drum), -12.0, -3.0),
    Layer(-3.0, [teeth]),
    Wall("body", Round(places.barrel, radius), -3.0, 0.0),
    Layer(0.0, [teeth]),
  ]
}

/// A wheel and the smaller pinion fixed to it. The previous wheel drives the
/// pinion, and the wheel drives the next pinion.
pub fn wheel(
  name: String,
  at: Point,
  angle: Float,
  gear: Gear,
  pinion: Gear,
) -> List(Piece(message)) {
  let radius = pitch_radius(gear)
  let rim = radius -. 6.0
  let pinion_radius = pitch_radius(pinion)
  let hub = pinion_radius +. 3.0
  let wheel_face =
    turned(at, angle, [
      fixed(name, fn() {
        [
          path("body", gear_outline(gear)),
          circle("line", origin, rim),
          circle("line", origin, hub),
          ..around(5, spoke(_, hub, rim))
        ]
      }),
    ])
  let pinion_face =
    turned(at, angle, [
      fixed(name <> "-pinion", fn() {
        [
          path("body", gear_outline(pinion)),
          circle("fine", origin, 1.8),
        ]
      }),
    ])
  list.append(slab(Round(at, radius), 3.0, wheel_face), [
    Wall("body", Round(at, pinion_radius), 0.0, 6.0),
    Layer(6.0, [pinion_face]),
  ])
}

fn spoke(angle: Float, inner: Float, outer: Float) -> Element(message) {
  let side = polar(origin, angle +. pi /. 2.0, 1.8)
  svg.g([], [
    line("fine", polar(side, angle, inner), polar(side, angle, outer)),
    line(
      "fine",
      polar(Point(0.0 -. side.x, 0.0 -. side.y), angle, inner),
      polar(Point(0.0 -. side.x, 0.0 -. side.y), angle, outer),
    ),
  ])
}
