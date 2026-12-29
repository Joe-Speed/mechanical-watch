import drawing/casing
import drawing/escapement
import drawing/face
import drawing/movement
import drawing/self_winding
import drawing/shapes.{type Piece}
import watch/parts.{
  type Part, type Winding, AutomaticBridge, Balance, BalanceCock, Barrel, Case,
  CaseBack, CentreWheel, Crystal, Dial, EscapeWheel, FourthWheel, Hands,
  Mainplate, MotionWork, PalletFork, Rotor, Stem, ThirdWheel, TrainBridge,
  WindingWheels,
}
import watch/train.{type Motion}

pub fn pieces(
  part: Part,
  winding: Winding,
  motion: Motion,
) -> List(Piece(message)) {
  let places = train.layout()
  case part {
    CaseBack -> casing.case_back()
    Rotor -> self_winding.rotor(motion)
    AutomaticBridge -> self_winding.automatic_bridge(places)
    WindingWheels -> self_winding.winding_wheels(places, motion)
    Stem -> casing.stem()
    Crystal -> casing.crystal()
    Case -> casing.watch_case(winding)
    Hands -> face.hands(places, motion)
    Dial -> face.dial(places)
    MotionWork -> face.motion_work(places, motion)
    BalanceCock -> escapement.balance_cock(places)
    Balance -> escapement.balance(places, motion)
    PalletFork -> escapement.pallet_fork(places, motion)
    TrainBridge -> movement.train_bridge(places)
    EscapeWheel -> escapement.escape_wheel(places, motion)
    FourthWheel ->
      movement.wheel(
        "fourth",
        places.fourth,
        motion.fourth,
        train.fourth_wheel,
        train.fourth_pinion,
      )
    ThirdWheel ->
      movement.wheel(
        "third",
        places.third,
        motion.third,
        train.third_wheel,
        train.third_pinion,
      )
    CentreWheel ->
      movement.wheel(
        "centre",
        places.centre,
        motion.centre,
        train.centre_wheel,
        train.centre_pinion,
      )
    Barrel -> movement.barrel(places, motion)
    Mainplate -> movement.mainplate(places)
  }
}
