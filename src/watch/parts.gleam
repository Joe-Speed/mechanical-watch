import gleam/float
import gleam/list

pub type Winding {
  Manual
  Automatic
}

pub type Part {
  CaseBack
  Rotor
  AutomaticBridge
  WindingWheels
  Stem
  Crystal
  Case
  Hands
  Dial
  MotionWork
  BalanceCock
  Balance
  PalletFork
  TrainBridge
  EscapeWheel
  FourthWheel
  ThirdWheel
  CentreWheel
  Barrel
  Mainplate
}

/// The mainplate is last because the rest of the movement is mounted on it.
const after_winding = [
  Stem,
  Crystal,
  Case,
  Hands,
  Dial,
  MotionWork,
  BalanceCock,
  Balance,
  PalletFork,
  TrainBridge,
  EscapeWheel,
  FourthWheel,
  ThirdWheel,
  CentreWheel,
  Barrel,
  Mainplate,
]

/// An automatic watch has every part of a manual one. The parts that wind it
/// sit just inside the case back.
pub fn removal_order(winding: Winding) -> List(Part) {
  case winding {
    Manual -> [CaseBack, ..after_winding]
    Automatic -> [
      CaseBack,
      Rotor,
      AutomaticBridge,
      WindingWheels,
      ..after_winding
    ]
  }
}

/// The mainplate stays where it is, so there is one step fewer than parts.
pub fn steps(winding: Winding) -> Int {
  list.length(removal_order(winding)) - 1
}

pub fn number(part: Part, winding: Winding) -> Int {
  let before =
    list.take_while(removal_order(winding), fn(other) { other != part })
  list.length(before) + 1
}

pub fn at_step(step: Int, winding: Winding) -> Result(Part, Nil) {
  list.find(removal_order(winding), fn(part) { number(part, winding) == step })
}

/// Keeps the same parts removed when the winding changes. The three winding
/// parts come after the first step.
pub fn convert_progress(progress: Float, to: Winding) -> Float {
  case to {
    Automatic if progress >. 1.0 -> progress +. 3.0
    Manual if progress >. 1.0 -> float.max(1.0, progress -. 3.0)
    _ -> progress
  }
}

/// True for the wheels that carry power from the mainspring to the balance.
pub fn in_gear_train(part: Part) -> Bool {
  case part {
    Barrel
    | CentreWheel
    | ThirdWheel
    | FourthWheel
    | EscapeWheel
    | PalletFork
    | Balance -> True
    _ -> False
  }
}
