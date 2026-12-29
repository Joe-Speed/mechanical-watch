import drawing/callout
import drawing/explosion
import drawing/part as part_drawing
import drawing/scene.{type Scene}
import drawing/shapes.{type Piece, Layer, Rod, Wall}
import drawing/solid
import gleam/list
import gleam/option.{Some}
import lustre/attribute.{attribute, class, classes}
import lustre/element.{type Element}
import lustre/element/keyed
import lustre/element/svg
import lustre/event
import maths/geometry.{Point, open_path, text}
import maths/projection
import maths/rotation.{type Rotation}
import maths/viewport.{type Viewport}
import watch/descriptions.{describe}
import watch/parts.{type Part}

pub fn view(
  scene: Scene,
  viewport: Viewport,
  train_only: Bool,
  on_select: fn(Part) -> message,
) -> Element(message) {
  let from_front = scene.camera.rotation.towards.z >=. 0.0
  let shown =
    explosion.painting_order(scene.disassembly, from_front)
    |> list.filter(fn(part) { !train_only || parts.in_gear_train(part) })

  svg.svg(
    [
      classes([#("stage", True), #("zoomed", viewport.is_zoomed(viewport))]),
      attribute(
        "viewBox",
        viewport.view_box(viewport, projection.sheet(scene.format)),
      ),
      attribute("role", "img"),
      attribute("tabindex", "0"),
      attribute(
        "aria-label",
        "Technical drawing of a mechanical watch. The arrow keys turn it. The parts list describes each numbered part.",
      ),
    ],
    [
      axis(scene),
      group(shown, part_view(_, scene, on_select)),
      group(shown, callout.view(_, scene, on_select)),
    ],
  )
}

/// Keys let Lustre move the parts, not redraw them, when their order changes.
fn group(
  shown: List(Part),
  view: fn(Part) -> Element(message),
) -> Element(message) {
  keyed.namespaced("http://www.w3.org/2000/svg", "g", [], {
    use part <- list.map(shown)
    #(describe(part).name, view(part))
  })
}

fn axis(scene: Scene) -> Element(message) {
  let winding = scene.disassembly.winding
  let middle = explosion.middle(winding, scene.spread)
  let reach = explosion.length(winding, scene.spread) /. 2.0 +. 70.0
  let at = projection.project(scene.camera, Point(0.0, 0.0), _)
  svg.path([
    class("axis"),
    attribute("opacity", text(scene.spread)),
    attribute("d", open_path([at(middle -. reach), at(middle +. reach)])),
  ])
}

fn part_view(
  part: Part,
  scene: Scene,
  on_select: fn(Part) -> message,
) -> Element(message) {
  let pieces =
    part_drawing.pieces(part, scene.disassembly.winding, scene.motion)
    |> furthest_first(scene.camera.rotation)
  svg.g(
    [
      classes([
        #("part", True),
        #("selected", scene.selected == Some(part)),
        #("in-place", explosion.is_in_place(part, scene.disassembly)),
      ]),
      event.on_click(on_select(part)),
    ],
    list.map(pieces, piece_view(_, part, scene)),
  )
}

/// Pieces are listed in order for a reader in front of the dial, or, for the
/// stem, for a reader facing the crown. From the other side the order reverses.
fn furthest_first(
  pieces: List(Piece(message)),
  rotation: Rotation,
) -> List(Piece(message)) {
  let in_order = case pieces {
    [Rod(..), ..] -> rotation.towards.x >=. 0.0
    _ -> rotation.towards.z >=. 0.0
  }
  case in_order {
    True -> pieces
    False -> list.reverse(pieces)
  }
}

fn piece_view(
  piece: Piece(message),
  part: Part,
  scene: Scene,
) -> Element(message) {
  let camera = scene.camera
  let front = explosion.depth(part, scene.disassembly)
  case piece {
    Layer(depth:, content:) ->
      svg.g(
        [attribute("transform", projection.plane(camera, front +. depth))],
        content,
      )
    Wall(style:, outline:, from:, to:) ->
      solid.wall(style, outline, front +. from, front +. to, camera)
    Rod(from:, to:, radius:, grooves:) -> {
      let shift = explosion.sideways(part, scene.disassembly)
      solid.rod(from +. shift, to +. shift, radius, grooves, front, camera)
    }
  }
}
