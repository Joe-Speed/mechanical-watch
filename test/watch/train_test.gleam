import gleam/float
import maths/geometry.{pi}
import watch/train

fn close(a: Float, b: Float) -> Bool {
  float.loosely_equals(a, b, tolerating: 0.0001)
}

fn turns_in(seconds: Float, angle: fn(train.Motion) -> Float) -> Float {
  let start = angle(train.motion(0.0))
  let end = angle(train.motion(seconds))
  { end -. start } /. { 2.0 *. pi }
}

pub fn wheels_turn_at_the_correct_rates_test() {
  assert close(turns_in(3600.0, fn(m) { m.centre }), 1.0)
  assert close(turns_in(3600.0, fn(m) { m.third }), -8.0)
  assert close(turns_in(60.0, fn(m) { m.fourth }), 1.0)
  assert close(turns_in(6.0, fn(m) { m.escape }), -1.0)
  assert close(turns_in(28_800.0, fn(m) { m.barrel }), -1.0)
  assert close(turns_in(43_200.0, fn(m) { m.hour_wheel }), 1.0)
}

pub fn hands_show_the_time_test() {
  let half_past_three = train.motion(12_600.0)
  assert close(geometry.degrees(half_past_three.hour_hand), 105.0)
  assert close(geometry.degrees(half_past_three.minute_hand), 3.5 *. 360.0)
}

pub fn escape_wheel_moves_half_a_tooth_each_beat_test() {
  let one_beat = 1.0 /. train.beats_per_second
  assert close(turns_in(one_beat, fn(m) { m.escape }), -1.0 /. 30.0)
}

pub fn escape_wheel_rests_between_beats_test() {
  assert train.stepped_seconds(0.1) == train.stepped_seconds(0.19)
}

pub fn pallet_fork_changes_side_each_beat_test() {
  let first = train.motion(0.1).pallet
  let second = train.motion(0.3).pallet
  assert close(first, 0.0 -. second)
  assert first != 0.0
}

pub fn gears_that_mesh_share_a_module_test() {
  assert train.barrel.module == train.centre_pinion.module
  assert train.centre_wheel.module == train.third_pinion.module
  assert train.third_wheel.module == train.fourth_pinion.module
  assert train.fourth_wheel.module == train.escape_pinion.module
  assert train.cannon_pinion.module == train.minute_wheel.module
  assert train.minute_pinion.module == train.hour_wheel.module
  assert train.rotor_gear.module == train.reversing_wheel.module
  assert train.reversing_pinion.module == train.ratchet_wheel.module
}

pub fn both_swings_of_the_rotor_wind_the_mainspring_test() {
  let at = fn(seconds) { train.motion(seconds) }
  assert at(0.4).rotor >. at(1.2).rotor
  assert at(2.0).rotor <. at(2.8).rotor
  assert at(0.4).ratchet_wheel >. at(1.2).ratchet_wheel
  assert at(2.0).ratchet_wheel >. at(2.8).ratchet_wheel
}
