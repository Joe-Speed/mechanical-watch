import drawing/shapes.{
  type Piece, Layer, Round, Wall, around, circle, fixed, gear_outline, line,
  origin, path, turned,
}
import gleam/int
import gleam/list
import lustre/attribute.{attribute, class}
import lustre/element.{type Element}
import lustre/element/svg
import maths/geometry.{pi, polar}
import watch/train.{type Layout, type Motion, pitch_radius}

pub fn hands(places: Layout, motion: Motion) -> List(Piece(message)) {
  [
    Layer(-3.0, [
      turned(places.fourth, motion.second_hand, [
        path("solid", "M-0.8 9 L-0.5 -24 L0.5 -24 L0.8 9 Z"),
        circle("solid", origin, 2.4),
      ]),
    ]),
    Layer(0.0, [
      turned(origin, motion.hour_hand, [
        path("solid", "M-2.6 0 L-5.4 -52 L0 -78 L5.4 -52 L2.6 0 Z"),
        circle("solid", origin, 7.0),
      ]),
    ]),
    Layer(3.0, [
      turned(origin, motion.minute_hand, [
        path("solid", "M-2 0 L-4 -84 L0 -122 L4 -84 L2 0 Z"),
        circle("solid", origin, 5.0),
        circle("body", origin, 2.0),
      ]),
    ]),
  ]
}

/// The hours from twelve o'clock. The small seconds circle replaces six.
const numerals = [
  "XII", "I", "II", "III", "IIII", "V", "", "VII", "VIII", "IX", "X", "XI",
]

pub fn dial(places: Layout) -> List(Piece(message)) {
  [
    Layer(-3.0, [
      fixed("dial-rear", fn() { [circle("body", origin, 147.0)] }),
    ]),
    Wall("body", Round(origin, 147.0), -3.0, 0.0),
    Layer(0.0, [
      fixed("dial", fn() {
        list.flatten([
          [
            circle("body", origin, 147.0),
            circle("fine", origin, 139.0),
            circle("fine", origin, 132.0),
          ],
          around(60, fn(angle) {
            line(
              "fine",
              polar(origin, angle, 132.0),
              polar(origin, angle, 139.0),
            )
          }),
          list.index_map(numerals, numeral),
          [
            circle("body", places.fourth, 30.0),
            circle("fine", places.fourth, 26.0),
          ],
          around(12, fn(angle) {
            line(
              "fine",
              polar(places.fourth, angle, 26.0),
              polar(places.fourth, angle, 30.0),
            )
          }),
          [circle("body", origin, 4.0)],
        ])
      }),
    ]),
  ]
}

fn numeral(name: String, hour: Int) -> Element(message) {
  let angle = 2.0 *. pi *. int.to_float(hour) /. 12.0
  turned(origin, angle, [
    svg.text(
      [
        class("numeral"),
        attribute("y", "-105"),
        attribute("text-anchor", "middle"),
      ],
      name,
    ),
  ])
}

/// The gears that turn the hour hand once for every twelve turns of the
/// minute hand.
pub fn motion_work(places: Layout, motion: Motion) -> List(Piece(message)) {
  let hour_radius = pitch_radius(train.hour_wheel)
  let minute_radius = pitch_radius(train.minute_wheel)
  let pinion_radius = pitch_radius(train.minute_pinion)
  let cannon_radius = pitch_radius(train.cannon_pinion)
  let minute_wheel =
    turned(places.minute_wheel, motion.minute_wheel, [
      fixed("minute-wheel", fn() {
        [
          path("body", gear_outline(train.minute_wheel)),
          circle("fine", origin, minute_radius -. 5.0),
        ]
      }),
    ])
  let cannon_pinion =
    turned(origin, motion.centre, [
      fixed("cannon-pinion", fn() {
        [path("body", gear_outline(train.cannon_pinion))]
      }),
    ])
  let minute_pinion =
    turned(places.minute_wheel, motion.minute_wheel, [
      fixed("minute-pinion", fn() {
        [
          path("body", gear_outline(train.minute_pinion)),
          circle("fine", origin, 1.6),
        ]
      }),
    ])
  let hour_wheel =
    turned(origin, motion.hour_wheel, [
      fixed("hour-wheel", fn() {
        [
          path("body", gear_outline(train.hour_wheel)),
          circle("fine", origin, hour_radius -. 4.0),
          circle("line", origin, 7.0),
          circle("fine", origin, 4.0),
        ]
      }),
    ])
  let minute_place = places.minute_wheel
  [
    Layer(-6.0, [minute_wheel, cannon_pinion]),
    Wall("body", Round(minute_place, minute_radius), -6.0, -3.0),
    Wall("body", Round(origin, cannon_radius), -6.0, 1.0),
    Layer(-3.0, [minute_wheel]),
    Wall("body", Round(minute_place, pinion_radius), -3.0, 4.0),
    Layer(1.0, [hour_wheel]),
    Wall("body", Round(origin, hour_radius), 1.0, 4.0),
    Layer(4.0, [minute_pinion, hour_wheel]),
  ]
}
