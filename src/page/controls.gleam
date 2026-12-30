import gleam/float
import gleam/int
import lustre/attribute.{attribute, class}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/event
import maths/geometry
import watch/clock.{type Speed, Paused, RealTime, Slow}
import watch/descriptions.{describe}
import watch/parts.{type Winding, Automatic, Manual}

pub type Events(message) {
  Events(
    on_slide: fn(String) -> message,
    on_travel: fn(Float) -> message,
    on_speed: fn(Speed) -> message,
  )
}

pub fn view(
  winding: Winding,
  progress: Float,
  speed: Speed,
  events: Events(message),
) -> Element(message) {
  let last = int.to_float(parts.steps(winding))
  html.section([class("controls"), attribute.aria_label("Controls")], [
    html.div([class("buttons")], [
      button("Assemble", progress <=. 0.0, events.on_travel(0.0)),
      button("Disassemble", progress >=. last, events.on_travel(last)),
      button("Previous step", progress <=. 0.0, {
        events.on_travel(float.ceiling(progress) -. 1.0)
      }),
      button("Next step", progress >=. last, {
        events.on_travel(float.floor(progress) +. 1.0)
      }),
    ]),
    html.label([class("slider")], [
      html.span([], [text(status(progress, winding))]),
      html.input([
        attribute.type_("range"),
        attribute.min("0"),
        attribute.max(int.to_string(parts.steps(winding))),
        attribute.step("0.01"),
        attribute.value(geometry.text(progress)),
        attribute("aria-label", "Stage of disassembly"),
        attribute("aria-valuetext", status(progress, winding)),
        event.on_input(events.on_slide),
      ]),
    ]),
    html.div(
      [class("speeds"), attribute.role("group"), attribute.aria_label("Speed")],
      [
        choice("Paused", Paused, speed, events.on_speed),
        choice("One tenth speed", Slow, speed, events.on_speed),
        choice("Real time", RealTime, speed, events.on_speed),
      ],
    ),
  ])
}

pub fn winding_switch(
  winding: Winding,
  on_choose: fn(Winding) -> message,
) -> Element(message) {
  html.div(
    [
      class("winding"),
      attribute.role("group"),
      attribute.aria_label("Winding"),
    ],
    [
      choice("Manual", Manual, winding, on_choose),
      choice("Automatic", Automatic, winding, on_choose),
    ],
  )
}

pub fn train_only(
  checked: Bool,
  on_check: fn(Bool) -> message,
) -> Element(message) {
  html.label([class("train-only")], [
    html.input([
      attribute.type_("checkbox"),
      attribute.checked(checked),
      event.on_check(on_check),
    ]),
    text("Gear train only"),
  ])
}

fn button(label: String, disabled: Bool, message: message) -> Element(message) {
  html.button(
    [
      attribute.type_("button"),
      attribute.disabled(disabled),
      event.on_click(message),
    ],
    [text(label)],
  )
}

fn choice(
  label: String,
  value: a,
  current: a,
  on_choose: fn(a) -> message,
) -> Element(message) {
  html.button(
    [
      attribute.type_("button"),
      attribute.aria_pressed(case value == current {
        True -> "true"
        False -> "false"
      }),
      event.on_click(on_choose(value)),
    ],
    [text(label)],
  )
}

fn status(progress: Float, winding: Winding) -> String {
  let step = float.truncate(float.ceiling(progress))
  case parts.at_step(step, winding) {
    Error(Nil) -> "The watch is assembled."
    Ok(part) ->
      "Step "
      <> int.to_string(step)
      <> " of "
      <> int.to_string(parts.steps(winding))
      <> ": "
      <> describe(part).name
  }
}
