import drawing/shapes.{
  type Piece, Angular, Layer, Round, Wall, around, circle, fixed, gear_outline,
  jewel, origin, path, screw, slab, turned,
}
import gleam/list
import maths/geometry.{
  type Point, Point, closed_path, curve, pi, placed, polar, radians,
}
import watch/train.{type Layout, type Motion, pitch_radius}

pub fn escape_wheel(places: Layout, motion: Motion) -> List(Piece(message)) {
  let pinion_radius = pitch_radius(train.escape_pinion)
  let wheel =
    turned(places.escape, motion.escape +. train.escape_wheel_offset(), [
      fixed("escape-wheel", fn() {
        [
          path(
            "body",
            geometry.escape_gear(train.escape_teeth, train.escape_radius),
          ),
          circle("fine", origin, train.escape_radius *. 0.55),
        ]
      }),
    ])
  let pinion =
    turned(places.escape, motion.escape, [
      fixed("escape-pinion", fn() {
        [
          path("body", gear_outline(train.escape_pinion)),
          circle("fine", origin, 1.2),
        ]
      }),
    ])
  [
    Layer(-2.0, [wheel]),
    Layer(0.0, [wheel]),
    Wall("body", Round(places.escape, pinion_radius), 0.0, 6.0),
    Layer(6.0, [pinion]),
  ]
}

/// The lever, with its pivot at the origin and its fork towards the balance.
const fork_body =
  "M-4 -13 L1 -11 Q2 -4 6 -2.2 L22 -1.8 L29 -4.4 L30 -2 L26 0 L30 2 L29 4.4 L22 1.8 L6 2.2 Q2 4 1 11 L-4 13 L-5 10 Q-3 4 -4.5 0 Q-3 -4 -5 -10 Z"

const pallet_stones =
  "M-7 -10.5 L-4 -13.6 L-1.4 -11.6 L-4.6 -8.6 Z M-7 10.5 L-4 13.6 L-1.4 11.6 L-4.6 8.6 Z"

pub fn pallet_fork(places: Layout, motion: Motion) -> List(Piece(message)) {
  let lever =
    turned(places.pallet, train.escapement_direction +. motion.pallet, [
      fixed("pallet-fork", fn() {
        [
          path("body", fork_body),
          path("solid", pallet_stones),
          circle("line", origin, 2.4),
        ]
      }),
    ])
  [Layer(-2.0, [lever]), Layer(0.0, [lever])]
}

pub fn balance(places: Layout, motion: Motion) -> List(Piece(message)) {
  let radius = train.balance_radius
  let hairspring =
    turned(places.balance, train.escapement_direction, [
      path("fine", geometry.spiral(4.0, 20.0, 7, motion.balance)),
    ])
  let wheel =
    turned(places.balance, motion.balance, [
      fixed("balance", fn() {
        [
          circle("line", origin, radius),
          circle("line", origin, radius -. 4.5),
          path("body", "M-31 -2.4 H31 V2.4 H-31 Z M-2.4 -31 V31 H2.4 V-31 Z"),
          circle("body", origin, 5.0),
          ..around(8, fn(angle) {
            circle("body", polar(origin, angle +. 0.39, radius), 2.2)
          })
        ]
      }),
    ])
  let roller =
    turned(places.balance, train.escapement_direction +. pi +. motion.balance, [
      circle("body", origin, 8.0),
      circle("solid", Point(6.0, 0.0), 1.5),
    ])
  [
    Layer(-7.0, [hairspring]),
    Layer(-3.0, [wheel]),
    Wall("edge", Round(places.balance, radius), -3.0, 0.0),
    Layer(0.0, [wheel]),
    Wall("body", Round(places.balance, 8.0), 0.0, 6.0),
    Layer(6.0, [roller]),
  ]
}

/// The corners of the bracket, clockwise, with the balance pivot at the origin.
fn cock_corners() -> List(Point) {
  let back = Point(-12.0, 9.0)
  let foot = Point(36.0, -30.0)
  list.flatten([
    [Point(-12.0, -9.0), Point(18.0, -13.0), foot],
    curve(foot, Point(56.0, 0.0), Point(36.0, 30.0)),
    [Point(18.0, 13.0), back],
    curve(back, Point(-18.0, 0.0), Point(-12.0, -8.0)),
  ])
}

pub fn balance_cock(places: Layout) -> List(Piece(message)) {
  let outward = radians(145.5)
  let corners = cock_corners()
  let outline = Angular(list.map(corners, placed(_, places.balance, outward)))
  slab(outline, 5.0, {
    turned(places.balance, outward, [
      fixed("balance-cock", fn() {
        [
          path("body", closed_path(corners)),
          circle("fine", origin, 9.0),
          jewel(origin),
          screw(Point(35.0, 0.0)),
        ]
      }),
    ])
  })
}
