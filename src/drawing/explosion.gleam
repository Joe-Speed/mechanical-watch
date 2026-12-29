import gleam/float
import gleam/int
import gleam/list
import maths/geometry.{mix, smooth}
import watch/parts.{
  type Part, Balance, BalanceCock, Barrel, Case, CaseBack, CentreWheel, Crystal,
  Dial, EscapeWheel, FourthWheel, Hands, Mainplate, MotionWork, PalletFork, Stem,
  ThirdWheel, TrainBridge, number,
}

const gap = 51.0

/// Places along the axis, counted in gaps from the mainplate. Positive is
/// towards the reader.
fn station(part: Part) -> Float {
  case part {
    Crystal -> 10.0
    Case -> 8.6
    Hands -> 5.6
    Dial -> 4.0
    MotionWork -> 2.5
    Stem -> 0.1
    Mainplate -> 0.0
    Barrel -> -1.9
    CentreWheel -> -2.9
    ThirdWheel -> -3.7
    FourthWheel -> -4.5
    EscapeWheel -> -5.4
    TrainBridge -> -7.0
    PalletFork -> -8.1
    Balance -> -8.9
    BalanceCock -> -9.8
    CaseBack -> -11.6
  }
}

pub fn painting_order(progress: Float, from_front: Bool) -> List(Part) {
  let order =
    list.sort(parts.removal_order, fn(a, b) {
      float.compare(station(a), station(b))
    })
  case from_front {
    True -> order
    False -> order |> list.reverse |> case_outside(progress)
  }
}

/// Seen from behind, a case that is still in place surrounds the movement, so
/// it is painted after everything except the case back.
fn case_outside(order: List(Part), progress: Float) -> List(Part) {
  case removed(Case, progress) >. 0.0 {
    True -> order
    False ->
      order
      |> list.filter(fn(part) { part != Case && part != CaseBack })
      |> list.append([Case, CaseBack])
  }
}

/// The depth of the front of each part when the watch is assembled. Each pinion
/// is level with the wheel that drives it.
fn resting_depth(part: Part) -> Float {
  case part {
    Crystal -> 32.0
    Case -> 28.0
    Hands -> 20.0
    Dial -> 12.0
    MotionWork -> 2.0
    Mainplate -> -6.0
    Stem -> -11.0
    Barrel -> -18.0
    CentreWheel -> -24.0
    ThirdWheel -> -30.0
    FourthWheel -> -36.0
    EscapeWheel -> -42.0
    PalletFork -> -42.0
    TrainBridge -> -47.0
    Balance -> -48.0
    BalanceCock -> -58.0
    CaseBack -> -67.0
  }
}

/// How far a part has been removed, from 0 to 1, when `progress` steps of the
/// disassembly are complete.
pub fn removed(part: Part, progress: Float) -> Float {
  smooth(progress -. int.to_float(number(part) - 1))
}

/// Parts in place are drawn see-through. The mainplate becomes solid once the
/// last part has been removed from it.
pub fn is_in_place(part: Part, progress: Float) -> Bool {
  case part {
    Mainplate -> progress <. int.to_float(parts.steps) -. 0.5
    _ -> removed(part, progress) <. 0.5
  }
}

pub fn depth(part: Part, progress: Float) -> Float {
  mix(resting_depth(part), station(part) *. gap, removed(part, progress))
}

/// The stem is the only part that is pulled out sideways.
pub fn sideways(part: Part, progress: Float) -> Float {
  case part {
    Stem -> 75.0 *. removed(Stem, progress)
    _ -> 0.0
  }
}

/// The extent of the watch in depth, from its back to its front. `amount` runs
/// from 0, assembled, to 1, fully separated.
pub fn length(amount: Float) -> Float {
  let assembled = resting_depth(Crystal) -. resting_depth(CaseBack)
  let separated = { station(Crystal) -. station(CaseBack) } *. gap
  mix(assembled, separated, amount)
}

pub fn middle(amount: Float) -> Float {
  let assembled = resting_depth(Crystal) +. resting_depth(CaseBack)
  let separated = { station(Crystal) +. station(CaseBack) } *. gap
  mix(assembled, separated, amount) /. 2.0
}
