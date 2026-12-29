import gleam/float
import maths/geometry.{type Point, Point, mix, text}
import maths/projection.{type Sheet}

pub const closest_zoom = 8.0

/// `left` and `top` are the corner of the visible area, in drawing units.
pub type Viewport {
  Viewport(zoom: Float, left: Float, top: Float)
}

pub const whole_sheet = Viewport(zoom: 1.0, left: 0.0, top: 0.0)

pub fn is_zoomed(viewport: Viewport) -> Bool {
  viewport.zoom >. 1.0
}

pub fn centre(viewport: Viewport, sheet: Sheet) -> Point {
  Point(
    viewport.left +. sheet.width /. viewport.zoom /. 2.0,
    viewport.top +. sheet.height /. viewport.zoom /. 2.0,
  )
}

/// Zooms by a factor while keeping one point of the drawing in place, so that
/// the part under the pointer stays under the pointer.
pub fn zoom(
  viewport: Viewport,
  sheet: Sheet,
  factor: Float,
  fixed: Point,
) -> Viewport {
  let zoom = float.clamp(viewport.zoom *. factor, min: 1.0, max: closest_zoom)
  let shrink = viewport.zoom /. zoom
  Viewport(
    zoom:,
    left: fixed.x -. { fixed.x -. viewport.left } *. shrink,
    top: fixed.y -. { fixed.y -. viewport.top } *. shrink,
  )
  |> within(sheet)
}

/// Moves the drawing with the pointer, so the visible area moves the other way.
pub fn move(
  viewport: Viewport,
  sheet: Sheet,
  across: Float,
  down: Float,
) -> Viewport {
  Viewport(..viewport, left: viewport.left -. across, top: viewport.top -. down)
  |> within(sheet)
}

/// Widens the view towards the whole sheet. The edges move at a steady rate, so
/// the view never passes the edge of the sheet on the way.
pub fn widen(viewport: Viewport, amount: Float) -> Viewport {
  Viewport(
    zoom: 1.0 /. mix(1.0 /. viewport.zoom, 1.0, amount),
    left: mix(viewport.left, 0.0, amount),
    top: mix(viewport.top, 0.0, amount),
  )
}

fn within(viewport: Viewport, sheet: Sheet) -> Viewport {
  let spare = 1.0 -. 1.0 /. viewport.zoom
  Viewport(
    ..viewport,
    left: float.clamp(viewport.left, min: 0.0, max: sheet.width *. spare),
    top: float.clamp(viewport.top, min: 0.0, max: sheet.height *. spare),
  )
}

pub fn view_box(viewport: Viewport, sheet: Sheet) -> String {
  text(viewport.left)
  <> " "
  <> text(viewport.top)
  <> " "
  <> text(sheet.width /. viewport.zoom)
  <> " "
  <> text(sheet.height /. viewport.zoom)
}
