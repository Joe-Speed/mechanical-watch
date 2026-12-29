import gleam/float
import maths/geometry.{Point}
import maths/projection.{Sheet}
import maths/viewport.{Viewport, whole_sheet}

const sheet = Sheet(1000.0, 500.0)

pub fn zoom_keeps_the_chosen_point_in_place_test() {
  let zoomed = viewport.zoom(whole_sheet, sheet, 2.0, Point(400.0, 100.0))
  // The point is 40% across and 20% down the visible area before and after.
  assert zoomed == Viewport(zoom: 2.0, left: 200.0, top: 50.0)
}

pub fn zoom_stays_within_its_limits_test() {
  let middle = Point(500.0, 250.0)
  assert viewport.zoom(whole_sheet, sheet, 0.5, middle) == whole_sheet
  assert viewport.zoom(whole_sheet, sheet, 100.0, middle).zoom
    == viewport.closest_zoom
}

pub fn zooming_out_returns_to_the_whole_sheet_test() {
  let zoomed = viewport.zoom(whole_sheet, sheet, 4.0, Point(900.0, 450.0))
  let out = viewport.zoom(zoomed, sheet, 0.25, Point(10.0, 10.0))
  assert float.loosely_equals(out.left, 0.0, tolerating: 0.0001)
  assert out.zoom == 1.0
}

pub fn the_drawing_cannot_be_moved_off_the_sheet_test() {
  let zoomed = Viewport(zoom: 2.0, left: 100.0, top: 100.0)
  assert viewport.move(zoomed, sheet, 30.0, -20.0)
    == Viewport(zoom: 2.0, left: 70.0, top: 120.0)
  assert viewport.move(zoomed, sheet, 9999.0, -9999.0)
    == Viewport(zoom: 2.0, left: 0.0, top: 250.0)
  assert viewport.move(whole_sheet, sheet, 50.0, 50.0) == whole_sheet
}

pub fn widening_ends_at_the_whole_sheet_test() {
  let zoomed = Viewport(zoom: 4.0, left: 750.0, top: 375.0)
  assert viewport.widen(zoomed, 0.0) == zoomed
  assert viewport.widen(zoomed, 1.0) == whole_sheet
}
