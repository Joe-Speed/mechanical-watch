import gleam/float
import gleam/int
import maths/geometry.{
  type Point, Point, angle_of, cos, mix, pi, polar, sin, smooth,
}

/// A gear's module is its pitch diameter divided by its number of teeth. Two
/// gears mesh only if they share the same module.
pub type Gear {
  Gear(teeth: Int, module: Float)
}

// Each pair below meshes. The first gear of a pair drives the second.
pub const barrel = Gear(teeth: 80, module: 1.35)

pub const centre_pinion = Gear(teeth: 10, module: 1.35)

pub const centre_wheel = Gear(teeth: 80, module: 1.2)

pub const third_pinion = Gear(teeth: 10, module: 1.2)

pub const third_wheel = Gear(teeth: 75, module: 1.1)

pub const fourth_pinion = Gear(teeth: 10, module: 1.1)

pub const fourth_wheel = Gear(teeth: 80, module: 0.95)

pub const escape_pinion = Gear(teeth: 8, module: 0.95)

pub const cannon_pinion = Gear(teeth: 12, module: 1.0)

pub const minute_wheel = Gear(teeth: 36, module: 1.0)

pub const minute_pinion = Gear(teeth: 10, module: 0.96)

pub const hour_wheel = Gear(teeth: 40, module: 0.96)

/// Five beats a second is 18,000 beats an hour.
pub const beats_per_second = 5.0

pub const escape_teeth = 15

pub const escape_radius = 19.0

pub const balance_radius = 36.0

const pallet_swing = 0.13

const balance_swing = 3.9

const fourth_distance = 72.0

const balance_distance = 34.0

const barrel_direction = -1.22

const minute_wheel_direction = -0.6

const escape_direction = 2.705

pub const escapement_direction = 3.75

pub type Layout {
  Layout(
    barrel: Point,
    centre: Point,
    third: Point,
    fourth: Point,
    escape: Point,
    pallet: Point,
    balance: Point,
    minute_wheel: Point,
  )
}

/// Angles in radians, clockwise from three o'clock, except for the hands,
/// which are measured clockwise from twelve o'clock.
pub type Motion {
  Motion(
    barrel: Float,
    centre: Float,
    third: Float,
    fourth: Float,
    escape: Float,
    pallet: Float,
    balance: Float,
    minute_wheel: Float,
    hour_wheel: Float,
    hour_hand: Float,
    minute_hand: Float,
    second_hand: Float,
  )
}

pub fn pitch_radius(gear: Gear) -> Float {
  int.to_float(gear.teeth) *. gear.module /. 2.0
}

fn spacing(a: Gear, b: Gear) -> Float {
  pitch_radius(a) +. pitch_radius(b)
}

/// The angle at the centre arbor between the fourth wheel, which is directly
/// below it, and the third wheel. This is the cosine rule.
fn third_direction() -> Float {
  let a = spacing(centre_wheel, third_pinion)
  let b = spacing(third_wheel, fourth_pinion)
  let c = fourth_distance
  let down = { a *. a -. b *. b +. c *. c } /. { 2.0 *. c }
  let assert Ok(across) = float.square_root(a *. a -. down *. down)
  angle_of(across, down)
}

pub fn layout() -> Layout {
  let centre = Point(0.0, 0.0)
  let fourth = Point(0.0, fourth_distance)
  let escape =
    polar(fourth, escape_direction, spacing(fourth_wheel, escape_pinion))
  let pallet = polar(escape, escapement_direction, pallet_distance())
  Layout(
    barrel: polar(centre, barrel_direction, spacing(barrel, centre_pinion)),
    centre:,
    third: polar(centre, third_direction(), spacing(centre_wheel, third_pinion)),
    fourth:,
    escape:,
    pallet:,
    balance: polar(pallet, escapement_direction, balance_distance),
    minute_wheel: polar(
      centre,
      minute_wheel_direction,
      spacing(cannon_pinion, minute_wheel),
    ),
  )
}

/// The pallet stones touch the wheel 30 degrees either side of the centre
/// line, so the pallet pivot sits where the two tangents meet.
fn pallet_distance() -> Float {
  escape_radius /. cos(pi /. 6.0)
}

/// The angle of a gear that is driven by another gear. `direction` points from
/// the driver to the driven gear. The result places a gap of the driven gear
/// opposite a tooth of the driver, so that the teeth interlock.
fn driven_angle(
  driver_angle: Float,
  driver: Gear,
  driven: Gear,
  direction: Float,
) -> Float {
  let driven_teeth = int.to_float(driven.teeth)
  let ratio = int.to_float(driver.teeth) /. driven_teeth
  let gap = pi /. driven_teeth
  direction +. pi -. gap +. { direction -. driver_angle } *. ratio
}

/// The wheels do not turn smoothly. The escapement releases them for a short
/// part of each beat and holds them still for the rest.
pub fn stepped_seconds(seconds: Float) -> Float {
  let beat = beat_at(seconds)
  { beat.count +. beat.release } /. beats_per_second
}

/// `count` is the number of beats completed. `release` runs from 0 to 1 while
/// the escapement lets the wheels move.
type Beat {
  Beat(count: Float, release: Float)
}

fn beat_at(seconds: Float) -> Beat {
  let beats = seconds *. beats_per_second
  let count = float.floor(beats)
  Beat(count:, release: smooth({ beats -. count } *. 4.0))
}

fn pallet_angle(seconds: Float) -> Float {
  let beat = beat_at(seconds)
  let from = case int.is_even(float.truncate(beat.count)) {
    True -> pallet_swing
    False -> 0.0 -. pallet_swing
  }
  mix(from, 0.0 -. from, beat.release)
}

type TrainAngles {
  TrainAngles(third: Float, fourth: Float, escape: Float)
}

/// Follows the power from the centre wheel to the escape wheel.
fn train_angles(centre: Float) -> TrainAngles {
  let places = layout()
  let to_fourth =
    angle_of(
      places.fourth.x -. places.third.x,
      places.fourth.y -. places.third.y,
    )
  let third =
    driven_angle(centre, centre_wheel, third_pinion, third_direction())
  let fourth = driven_angle(third, third_wheel, fourth_pinion, to_fourth)
  let escape =
    driven_angle(fourth, fourth_wheel, escape_pinion, escape_direction)
  TrainAngles(third:, fourth:, escape:)
}

/// How far the escape wheel is turned on its own pinion, so that a tooth rests
/// on a pallet stone at the start of every beat.
pub fn escape_wheel_offset() -> Float {
  escapement_direction +. pi /. 6.0 -. train_angles(0.0).escape
}

/// The angle of every moving part at a time given in seconds since midnight.
pub fn motion(seconds: Float) -> Motion {
  let stepped = stepped_seconds(seconds)
  let centre = 2.0 *. pi *. stepped /. 3600.0
  let TrainAngles(third:, fourth:, escape:) = train_angles(centre)
  let minute_angle =
    driven_angle(centre, cannon_pinion, minute_wheel, minute_wheel_direction)
  Motion(
    barrel: driven_angle(centre, centre_pinion, barrel, barrel_direction),
    centre:,
    third:,
    fourth:,
    escape:,
    pallet: pallet_angle(seconds),
    balance: balance_swing *. sin(pi *. beats_per_second *. seconds),
    minute_wheel: minute_angle,
    hour_wheel: driven_angle(
      minute_angle,
      minute_pinion,
      hour_wheel,
      minute_wheel_direction +. pi,
    ),
    hour_hand: centre /. 12.0,
    minute_hand: centre,
    second_hand: centre *. 60.0,
  )
}
