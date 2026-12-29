import drawing/explosion.{type Disassembly}
import gleam/option.{type Option}
import maths/geometry.{smooth}
import maths/projection.{type Camera, type Format}
import maths/rotation.{type Rotation}
import watch/parts.{type Part}
import watch/train.{type Motion}

/// `spread` runs from 0 to 1 as the watch turns from the front to the side,
/// which happens during the first three steps.
pub type Scene {
  Scene(
    format: Format,
    disassembly: Disassembly,
    motion: Motion,
    selected: Option(Part),
    spread: Float,
    camera: Camera,
  )
}

/// `turned` is how far the reader has turned the watch by dragging it.
pub fn scene(
  format: Format,
  disassembly: Disassembly,
  motion: Motion,
  turned: Rotation,
  selected: Option(Part),
) -> Scene {
  let spread = smooth(disassembly.progress /. 3.0)
  let camera =
    projection.camera(
      projection.sheet(format),
      projection.starting_rotation(format, spread) |> rotation.then(turned),
      explosion.middle(disassembly.winding, spread),
      explosion.length(disassembly.winding, spread),
    )
  Scene(format:, disassembly:, motion:, selected:, spread:, camera:)
}
