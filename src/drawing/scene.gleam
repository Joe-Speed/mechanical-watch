import drawing/explosion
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
    progress: Float,
    motion: Motion,
    selected: Option(Part),
    spread: Float,
    camera: Camera,
  )
}

/// `turned` is how far the reader has turned the watch by dragging it.
pub fn scene(
  format: Format,
  progress: Float,
  motion: Motion,
  turned: Rotation,
  selected: Option(Part),
) -> Scene {
  let spread = smooth(progress /. 3.0)
  let camera =
    projection.camera(
      projection.sheet(format),
      projection.starting_rotation(format, spread) |> rotation.then(turned),
      explosion.middle(spread),
      explosion.length(spread),
    )
  Scene(format:, progress:, motion:, selected:, spread:, camera:)
}
