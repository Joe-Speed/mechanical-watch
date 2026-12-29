import gleam/list
import maths/geometry.{Point, polar}
import maths/projection.{Tall, Wide}
import maths/rotation.{facing}

pub fn the_watch_fits_the_sheet_from_every_angle_test() {
  use format <- list.each([Wide, Tall])
  use across <- list.each([0.0, 0.6, 1.2, 1.6, 2.5, 4.0])
  use down <- list.each([-1.6, -0.7, 0.0, 0.3, 1.6, 2.8])
  let sheet = projection.sheet(format)
  let camera =
    projection.camera(sheet, rotation.turn(facing, across, down), -50.0, 1080.0)
  use depth <- list.each([-590.0, 490.0])
  use angle <- list.each([0.0, 0.8, 1.6, 2.4, 3.1, 3.9, 4.7, 5.5])
  let rim = polar(Point(0.0, 0.0), angle, 206.0)
  let seen = projection.project(camera, rim, depth)
  assert seen.x >=. 0.0 && seen.x <=. sheet.width
  assert seen.y >=. 0.0 && seen.y <=. sheet.height
}
