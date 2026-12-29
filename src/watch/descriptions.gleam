import watch/parts.{
  type Part, AutomaticBridge, Balance, BalanceCock, Barrel, Case, CaseBack,
  CentreWheel, Crystal, Dial, EscapeWheel, FourthWheel, Hands, Mainplate,
  MotionWork, PalletFork, Rotor, Stem, ThirdWheel, TrainBridge, WindingWheels,
}

pub type Description {
  Description(name: String, purpose: String, detail: String)
}

pub fn describe(part: Part) -> Description {
  case part {
    CaseBack ->
      Description(
        "Case back",
        "The case back closes the rear of the case and protects the movement from dust and moisture.",
        "Case backs are screwed in, pressed in or held by small screws. A watchmaker removes the case back first, because it gives access to the movement.",
      )
    Rotor ->
      Description(
        "Rotor",
        "The rotor is a weighted half disc that turns freely about the centre of the watch. It swings as the wrist moves, and this winds the mainspring.",
        "The rim is made of a dense metal, often a tungsten alloy, so that small movements turn the rotor. A watch that is not worn stops after the mainspring has unwound, which usually takes about two days.",
      )
    AutomaticBridge ->
      Description(
        "Automatic bridge",
        "The automatic bridge holds the rotor and the winding wheels.",
        "It is usually removed as a single unit with the wheels attached. The movement beneath it is almost the same as that of a manual watch.",
      )
    WindingWheels ->
      Description(
        "Winding wheels",
        "The winding wheels carry the motion of the rotor to the mainspring.",
        "The rotor swings in both directions. The reversing wheel turns its pinion in one direction only, so both swings wind the spring. The gears reduce the speed and increase the force. When the spring is full, its outer end slips inside the barrel, which prevents overwinding.",
      )
    Stem ->
      Description(
        "Winding stem and crown",
        "The crown is the knob on the side of the case. The stem is the shaft that connects it to the movement.",
        "Turning the crown winds the mainspring. Pulling the crown out by one position connects the stem to the motion work instead, so that the hands can be set.",
      )
    Crystal ->
      Description(
        "Crystal",
        "The crystal is the transparent cover over the dial.",
        "It is made of acrylic, mineral glass or synthetic sapphire. Sapphire has a hardness of 9 on the Mohs scale and is difficult to scratch.",
      )
    Case ->
      Description(
        "Case",
        "The case holds the movement, dial and crystal together. The strap is attached to its four lugs.",
        "Most cases are made of 316L stainless steel. The diameter given for a watch is normally the width of the case without the crown.",
      )
    Hands ->
      Description(
        "Hands",
        "The hands show the hours, the minutes and the seconds.",
        "The hour and minute hands are carried by the motion work at the centre of the watch. The small seconds hand is carried directly by the fourth wheel.",
      )
    Dial ->
      Description(
        "Dial",
        "The dial is the face of the watch and carries the hour and minute markings.",
        "Short feet on the back of the dial fit into holes in the mainplate. The smaller circle at six o'clock shows the seconds.",
      )
    MotionWork ->
      Description(
        "Motion work",
        "The motion work is a set of gears beneath the dial that drives the hour hand from the minute hand.",
        "A 12-tooth cannon pinion drives a 36-tooth minute wheel. A 10-tooth pinion on that wheel drives the 40-tooth hour wheel. The two reductions of 3 to 1 and 4 to 1 multiply to 12 to 1.",
      )
    BalanceCock ->
      Description(
        "Balance cock",
        "The balance cock is a bracket that supports the upper pivot of the balance.",
        "A cock is fixed to the mainplate at one end only, whereas a bridge is fixed at two or more points. The outer end of the hairspring is attached to the balance cock.",
      )
    Balance ->
      Description(
        "Balance and hairspring",
        "The balance is a weighted wheel that swings to and fro at a steady rate. It is the part that keeps the time.",
        "The hairspring returns the balance to its centre after each swing. The period depends on the inertia of the wheel and the stiffness of the spring. This balance completes 2.5 full oscillations a second, which is 18,000 beats an hour.",
      )
    PalletFork ->
      Description(
        "Pallet fork",
        "The pallet fork connects the balance to the escape wheel. It releases the wheel by half the space between two teeth at each beat.",
        "Two pallet stones, usually synthetic ruby, stop the teeth of the escape wheel in turn. Each release also gives the balance a small push, which replaces the energy lost to friction. The ticking sound comes from the stones and the teeth meeting.",
      )
    TrainBridge ->
      Description(
        "Train bridge",
        "The train bridge holds the upper pivots of the barrel and the gear train.",
        "The pivots turn in synthetic rubies, known as jewels, which reduce friction and wear. Many movements use separate bridges for the barrel and the train. This drawing combines them.",
      )
    EscapeWheel ->
      Description(
        "Escape wheel",
        "The escape wheel is the last wheel of the gear train. The pallet fork stops and releases its 15 teeth.",
        "It turns once every six seconds, in steps. Each tooth passes two pallet stones, so one turn takes 30 beats.",
      )
    FourthWheel ->
      Description(
        "Fourth wheel",
        "The fourth wheel turns once a minute and carries the small seconds hand.",
        "It has 80 teeth and drives the 8-tooth pinion of the escape wheel. The escape wheel therefore turns ten times for each turn of the fourth wheel.",
      )
    ThirdWheel ->
      Description(
        "Third wheel",
        "The third wheel transmits power from the centre wheel to the fourth wheel.",
        "It turns once every 7.5 minutes. It has 75 teeth and drives the 10-tooth pinion of the fourth wheel. An intermediate wheel is needed so that the fourth wheel turns clockwise.",
      )
    CentreWheel ->
      Description(
        "Centre wheel",
        "The centre wheel turns once an hour and drives the minute hand.",
        "It has 80 teeth and drives the 10-tooth pinion of the third wheel. The two stages from the centre wheel to the fourth wheel multiply to 60 to 1, which is the ratio between minutes and hours.",
      )
    Barrel ->
      Description(
        "Mainspring barrel",
        "The barrel is a toothed drum that contains the mainspring, which is the power source of the watch.",
        "The mainspring is a coiled strip of metal. As it unwinds it turns the barrel, which drives the centre wheel. This barrel turns once every eight hours.",
      )
    Mainplate ->
      Description(
        "Mainplate",
        "The mainplate is the base of the movement. The wheels, bridges and dial are mounted on it.",
        "It is usually made of brass and plated with nickel, rhodium or gold. It holds the lower pivots of the wheels. It is the only part that remains in place in this drawing.",
      )
  }
}
