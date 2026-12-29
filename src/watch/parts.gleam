import gleam/list

pub type Part {
  CaseBack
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

/// Every part, in the order in which it is removed. The mainplate is last
/// because the rest of the movement is mounted on it.
pub const removal_order = [
  CaseBack,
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

/// The mainplate stays where it is, so there is one step fewer than parts.
pub const steps = 16

pub fn number(part: Part) -> Int {
  case part {
    CaseBack -> 1
    Stem -> 2
    Crystal -> 3
    Case -> 4
    Hands -> 5
    Dial -> 6
    MotionWork -> 7
    BalanceCock -> 8
    Balance -> 9
    PalletFork -> 10
    TrainBridge -> 11
    EscapeWheel -> 12
    FourthWheel -> 13
    ThirdWheel -> 14
    CentreWheel -> 15
    Barrel -> 16
    Mainplate -> 17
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

pub fn at_step(step: Int) -> Result(Part, Nil) {
  list.find(removal_order, fn(part) { number(part) == step })
}
