import gleam/float
import gleam/int
import lustre/attribute.{attribute, class}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/event
import maths/geometry
import watch/clock.{type Speed, Paused, RealTime, Slow}
import watch/descriptions.{describe}
import watch/parts

pub type Events(message) {
  Events(
    on_slide: fn(String) -> message,
    on_travel: fn(Float) -> message,
    on_speed: fn(Speed) -> message,
    on_train_only: fn(Bool) -> message,
  )
}

pub fn view(
  progress: Float,
  speed: Speed,
  train_only: Bool,
  events: Events(message),
) -> Element(message) {
  let last = int.to_float(parts.steps)
  html.section([class("controls"), attribute.aria_label("Controls")], [
    html.div([class("buttons")], [
      button("Assemble", progress <=. 0.0, events.on_travel(0.0)),
      button("Previous step", progress <=. 0.0, {
        events.on_travel(float.ceiling(progress) -. 1.0)
      }),
      button("Next step", progress >=. last, {
        events.on_travel(float.floor(progress) +. 1.0)
      }),
      button("Disassemble", progress >=. last, events.on_travel(last)),
    ]),
    html.label([class("slider")], [
      html.span([], [text(status(progress))]),
      html.input([
        attribute.type_("range"),
        attribute.min("0"),
        attribute.max(int.to_string(parts.steps)),
        attribute.step("0.01"),
        attribute.value(geometry.text(progress)),
        attribute("aria-label", "Stage of disassembly"),
        attribute("aria-valuetext", status(progress)),
        event.on_input(events.on_slide),
      ]),
    ]),
    html.div(
      [class("speeds"), attribute.role("group"), attribute.aria_label("Speed")],
      [
        speed_button("Paused", Paused, speed, events.on_speed),
        speed_button("One tenth speed", Slow, speed, events.on_speed),
        speed_button("Real time", RealTime, speed, events.on_speed),
      ],
    ),
    html.label([class("train-only")], [
      html.input([
        attribute.type_("checkbox"),
        attribute.checked(train_only),
        event.on_check(events.on_train_only),
      ]),
      text("Gear train only"),
    ]),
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

fn speed_button(
  label: String,
  speed: Speed,
  current: Speed,
  on_speed: fn(Speed) -> message,
) -> Element(message) {
  html.button(
    [
      attribute.type_("button"),
      attribute.aria_pressed(case speed == current {
        True -> "true"
        False -> "false"
      }),
      event.on_click(on_speed(speed)),
    ],
    [text(label)],
  )
}

fn status(progress: Float) -> String {
  let step = float.truncate(float.ceiling(progress))
  case parts.at_step(step) {
    Error(Nil) -> "The watch is assembled."
    Ok(part) ->
      "Step "
      <> int.to_string(step)
      <> " of "
      <> int.to_string(parts.steps)
      <> ": "
      <> describe(part).name
  }
}
