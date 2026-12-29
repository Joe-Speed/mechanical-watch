import drawing/explosion
import drawing/scene.{type Scene}
import drawing/shapes
import gleam/float
import gleam/int
import gleam/option.{Some}
import lustre/attribute.{attribute, class, classes}
import lustre/element.{type Element}
import lustre/element/svg
import lustre/event
import maths/geometry.{type Point, Point, open_path, smooth, text}
import maths/projection.{Tall, Wide}
import watch/parts.{
  type Part, AutomaticBridge, Balance, BalanceCock, Barrel, Case, CaseBack,
  CentreWheel, Crystal, Dial, EscapeWheel, FourthWheel, Hands, Mainplate,
  MotionWork, PalletFork, Rotor, Stem, ThirdWheel, TrainBridge, WindingWheels,
}
import watch/train

const row_distance = 200.0

pub fn view(
  part: Part,
  scene: Scene,
  on_select: fn(Part) -> message,
) -> Element(message) {
  let visible = visibility(part, scene)
  let end = leader_end(part, scene)
  let at = circle_centre(part, scene, end)
  let radius = case scene.format {
    Wide -> 12.0
    Tall -> 17.0
  }

  svg.g(
    [
      classes([
        #("balloon", True),
        #("selected", scene.selected == Some(part)),
      ]),
      attribute("opacity", text(visible)),
      attribute("pointer-events", case visible >. 0.5 {
        True -> "auto"
        False -> "none"
      }),
      event.on_click(on_select(part)),
    ],
    [
      svg.path([class("leader"), attribute("d", open_path([at, end]))]),
      shapes.circle("leader-end", end, 2.0),
      shapes.circle("ring", at, radius),
      svg.text(
        [
          attribute("x", text(at.x)),
          attribute("y", text(at.y +. radius *. 0.38)),
          attribute("font-size", text(radius *. 1.1)),
          attribute("text-anchor", "middle"),
        ],
        int.to_string(parts.number(part, scene.disassembly.winding)),
      ),
    ],
  )
}

/// A callout appears as its part is removed. The mainplate is never removed, so
/// its callout appears as the watch turns. All of them fade when the reader
/// looks along the axis, because they would cover each other.
fn visibility(part: Part, scene: Scene) -> Float {
  let shown = case part {
    Mainplate -> scene.spread
    _ -> explosion.removed(part, scene.disassembly)
  }
  shown *. smooth(axis_on_screen(scene).length *. 3.0 -. 0.6)
}

type AxisOnScreen {
  AxisOnScreen(x: Float, y: Float, length: Float)
}

fn axis_on_screen(scene: Scene) -> AxisOnScreen {
  let x = scene.camera.rotation.right.z
  let y = scene.camera.rotation.down.z
  let assert Ok(length) = float.square_root(x *. x +. y *. y)
  let divisor = float.max(length, 0.001)
  AxisOnScreen(x: x /. divisor, y: y /. divisor, length:)
}

fn leader_end(part: Part, scene: Scene) -> Point {
  let place = anchor(part)
  let shift = explosion.sideways(part, scene.disassembly)
  projection.project(
    scene.camera,
    Point(place.x +. shift, place.y),
    explosion.depth(part, scene.disassembly),
  )
}

/// The circles stand in a row beside the axis. The stem is pulled out sideways,
/// so its circle is placed below the crown instead.
fn circle_centre(part: Part, scene: Scene, end: Point) -> Point {
  let depth = explosion.depth(part, scene.disassembly)
  let on_axis = projection.project(scene.camera, Point(0.0, 0.0), depth)
  let axis = axis_on_screen(scene)
  let distance = row_distance *. scene.camera.scale
  case part {
    Stem -> Point(end.x, end.y +. 60.0)
    _ -> Point(on_axis.x +. axis.y *. distance, on_axis.y -. axis.x *. distance)
  }
}

fn anchor(part: Part) -> Point {
  let places = train.layout()
  case part {
    CaseBack -> Point(0.0, -160.0)
    Crystal -> Point(0.0, -140.0)
    Case -> Point(0.0, -166.0)
    Dial | Mainplate -> Point(0.0, -146.0)
    Hands | Rotor | AutomaticBridge -> Point(0.0, 0.0)
    WindingWheels -> places.reversing_wheel
    Stem -> Point(184.0, 0.0)
    TrainBridge -> Point(0.0, -144.0)
    MotionWork | CentreWheel -> places.centre
    Barrel -> places.barrel
    ThirdWheel -> places.third
    FourthWheel -> places.fourth
    EscapeWheel -> places.escape
    PalletFork -> places.pallet
    Balance | BalanceCock -> places.balance
  }
}
