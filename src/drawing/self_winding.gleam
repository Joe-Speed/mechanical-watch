import drawing/shapes.{
  type Piece, Angular, Layer, Round, Wall, circle, fixed, gear_outline, jewel,
  line, origin, path, screw, slab, turned,
}
import gleam/int
import gleam/list
import maths/geometry.{
  type Point, Point, angle_of, closed_path, indices, pi, placed, polar,
}
import watch/train.{type Layout, type Motion, pitch_radius}

const rotor_radius = 138.0

const rim_radius = 114.0

const hub_radius = 16.0

/// Points along part of a circle, clockwise from an angle.
fn arc(
  centre: Point,
  radius: Float,
  from: Float,
  sweep: Float,
  count: Int,
) -> List(Point) {
  use index <- list.map(indices(count + 1))
  let along = int.to_float(index) /. int.to_float(count)
  polar(centre, from +. sweep *. along, radius)
}

/// The rotor is a half disc, so its weight always falls to the lowest side. A
/// heavy rim adds to that weight.
pub fn rotor(motion: Motion) -> List(Piece(message)) {
  let plate =
    list.append(
      arc(origin, rotor_radius, 0.0, pi, 30),
      arc(origin, hub_radius, pi, pi, 10),
    )
  let rim =
    list.append(
      arc(origin, rotor_radius, 0.0, pi, 30),
      list.reverse(arc(origin, rim_radius, 0.0, pi, 30)),
    )
  let outline = fn(corners) {
    Angular(list.map(corners, placed(_, origin, motion.rotor)))
  }
  let rim_face =
    turned(origin, motion.rotor, [
      fixed("rotor-rim", fn() { [path("body", closed_path(rim))] }),
    ])
  let plate_face =
    turned(origin, motion.rotor, [
      fixed("rotor", fn() {
        [
          path("body", closed_path(plate)),
          path("fine", geometry.open_path(arc(origin, rim_radius, 0.0, pi, 30))),
          path("fine", geometry.open_path(arc(origin, 40.0, 0.0, pi, 20))),
          circle("body", origin, 10.0),
          line("fine", Point(-10.0, 0.0), Point(10.0, 0.0)),
        ]
      }),
    ])
  let gear =
    turned(origin, motion.rotor, [
      fixed("rotor-gear", fn() {
        [
          path("body", gear_outline(train.rotor_gear)),
          circle("fine", origin, 3.0),
        ]
      }),
    ])
  list.flatten([
    [
      Layer(-8.0, [rim_face]),
      Wall("body", outline(rim), -8.0, -3.0),
    ],
    slab(outline(plate), 3.0, plate_face),
    [
      Wall("body", Round(origin, pitch_radius(train.rotor_gear)), 0.0, 10.0),
      Layer(10.0, [gear]),
    ],
  ])
}

/// The bridge runs from the centre of the watch to the barrel.
pub fn automatic_bridge(places: Layout) -> List(Piece(message)) {
  let direction = angle_of(places.barrel.x, places.barrel.y)
  let quarter = pi /. 2.0
  let corners =
    list.append(
      arc(places.barrel, 38.0, direction -. quarter, pi, 12),
      arc(origin, 38.0, direction +. quarter, pi, 12),
    )
  slab(Angular(corners), 4.0, {
    use <- fixed("automatic-bridge")
    [
      path("body", closed_path(corners)),
      circle("body", origin, 11.0),
      jewel(places.reversing_wheel),
      jewel(places.barrel),
      screw(polar(places.barrel, direction, 28.0)),
      screw(polar(origin, direction +. pi, 28.0)),
    ]
  })
}

/// The reversing wheel follows the rotor both ways, but the pinion beneath it
/// only ever turns one way. The ratchet wheel therefore always winds.
pub fn winding_wheels(places: Layout, motion: Motion) -> List(Piece(message)) {
  let at = places.reversing_wheel
  let reversing_wheel =
    turned(at, motion.reversing_wheel, [
      fixed("reversing-wheel", fn() {
        [
          path("body", gear_outline(train.reversing_wheel)),
          circle("line", origin, 18.0),
          circle("fine", origin, 8.0),
          circle("fine", origin, 1.8),
        ]
      }),
    ])
  let pinion =
    turned(at, motion.reversing_pinion, [
      fixed("reversing-pinion", fn() {
        [
          path("body", gear_outline(train.reversing_pinion)),
          circle("fine", origin, 1.8),
        ]
      }),
    ])
  let ratchet =
    turned(places.barrel, motion.ratchet_wheel, [
      fixed("ratchet-wheel", fn() {
        [
          path("body", gear_outline(train.ratchet_wheel)),
          circle("fine", origin, 20.0),
          path("line", "M-4 -4 H4 V4 H-4 Z"),
        ]
      }),
    ])
  let wheel_edge = Round(at, pitch_radius(train.reversing_wheel))
  let pinion_edge = Round(at, pitch_radius(train.reversing_pinion))
  let ratchet_edge = Round(places.barrel, pitch_radius(train.ratchet_wheel))
  list.flatten([
    slab(wheel_edge, 3.0, reversing_wheel)
      |> list.map(shapes.moved(_, -4.0)),
    [Wall("body", pinion_edge, -4.0, 0.0)],
    slab(ratchet_edge, 3.0, ratchet),
    [Layer(0.0, [pinion])],
  ])
}
