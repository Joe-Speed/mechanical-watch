import browser/gestures
import browser/window
import drawing/explosion.{Disassembly}
import drawing/scene
import drawing/stage
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import lustre
import lustre/attribute.{class}
import lustre/effect.{type Effect}
import lustre/element.{type Element, text}
import lustre/element/html
import maths/geometry.{type Point, Point, mix, smooth}
import maths/projection.{type Format, Tall, Wide}
import maths/rotation.{type Rotation}
import maths/viewport.{type Viewport}
import page/controls
import page/footer
import page/notes
import page/view_buttons
import watch/clock.{type Speed, Paused, RealTime}
import watch/parts.{type Part, type Winding, Manual}
import watch/train

/// A long journey takes less time for each step than a short one.
const seconds_to_start = 0.35

const seconds_per_step = 0.2

/// How far the watch turns, in radians, for each pixel of a drag.
const turn_per_pixel = 0.008

/// How long the view takes to return after a reset, in seconds.
const return_time = 0.7

/// A tab that was in the background reports one very long frame.
const longest_frame = 0.1

/// `progress` counts the steps of disassembly completed, and `journey` is
/// the animation towards another step. `seconds` is the time shown by the hands,
/// and `turned` is how far the reader has turned the watch.
pub type Model {
  Model(
    winding: Winding,
    progress: Float,
    journey: Option(Journey),
    speed: Speed,
    seconds: Float,
    train_only: Bool,
    selected: Option(Part),
    format: Format,
    turned: Rotation,
    viewport: Viewport,
    returning: Option(Return),
    last_frame: Float,
    reduced_motion: Bool,
  )
}

/// `done` runs from 0 to 1 as the disassembly moves between two steps.
pub type Journey {
  Journey(from: Float, to: Float, done: Float)
}

/// The view that a reset started from, and how much of the way back is done,
/// from 0 to 1.
pub type Return {
  Return(turned: Rotation, viewport: Viewport, done: Float)
}

pub type Message {
  FrameStarted(stamp: Float, local_time: Float)
  SliderMoved(String)
  TravelRequested(Float)
  WindingChosen(Winding)
  SpeedChosen(Speed)
  TrainOnlyChosen(Bool)
  PartSelected(Part)
  WindowNarrowed(Bool)
  WatchTurned(across: Float, down: Float)
  DrawingMoved(across: Float, down: Float)
  DrawingZoomed(factor: Float, fixed: Point)
  ZoomButtonPressed(factor: Float)
  ViewReset
}

pub fn main() -> Nil {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}

fn init(_: Nil) -> #(Model, Effect(Message)) {
  let reduced_motion = window.prefers_reduced_motion()
  let model =
    Model(
      winding: Manual,
      progress: 0.0,
      journey: None,
      speed: case reduced_motion {
        True -> Paused
        False -> RealTime
      },
      seconds: window.local_time(),
      train_only: False,
      selected: None,
      format: format(window.is_narrow()),
      turned: rotation.facing,
      viewport: viewport.whole_sheet,
      returning: None,
      last_frame: 0.0,
      reduced_motion:,
    )
  #(model, effect.batch([next_frame(), watch_width(), watch_gestures()]))
}

/// Asks the browser for one more frame. Each frame asks for the next.
fn next_frame() -> Effect(Message) {
  use dispatch <- effect.from
  use stamp, local_time <- window.on_next_frame
  dispatch(FrameStarted(stamp, local_time))
}

fn watch_width() -> Effect(Message) {
  use dispatch <- effect.from
  use narrow <- window.on_narrow_change
  dispatch(WindowNarrowed(narrow))
}

fn watch_gestures() -> Effect(Message) {
  use dispatch, _root <- effect.after_paint
  gestures.on_gesture(
    ".stage",
    fn(across, down) { dispatch(WatchTurned(across, down)) },
    fn(across, down) { dispatch(DrawingMoved(across, down)) },
    fn(factor, x, y) { dispatch(DrawingZoomed(factor, Point(x, y))) },
  )
}

fn format(narrow: Bool) -> Format {
  case narrow {
    True -> Tall
    False -> Wide
  }
}

fn update(model: Model, message: Message) -> #(Model, Effect(Message)) {
  let next = case message {
    FrameStarted(..) -> next_frame()
    _ -> effect.none()
  }
  #(respond(model, message), next)
}

fn respond(model: Model, message: Message) -> Model {
  let sheet = projection.sheet(model.format)
  case message {
    FrameStarted(stamp, local_time) -> advance(model, stamp, local_time)
    SliderMoved(value) ->
      Model(
        ..model,
        progress: parse_progress(value, model.winding)
          |> result.unwrap(model.progress),
        journey: None,
      )
    TravelRequested(step) -> travel(model, step)
    WindingChosen(winding) if winding == model.winding -> model
    WindingChosen(winding) -> change_winding(model, winding)
    SpeedChosen(speed) -> Model(..model, speed:)
    TrainOnlyChosen(train_only) -> Model(..model, train_only:)
    PartSelected(part) -> Model(..model, selected: toggle(model.selected, part))
    WindowNarrowed(narrow) ->
      Model(
        ..model,
        format: format(narrow),
        viewport: viewport.whole_sheet,
        returning: None,
      )
    WatchTurned(across, down) ->
      Model(
        ..model,
        turned: rotation.turn(
          model.turned,
          across *. turn_per_pixel,
          down *. turn_per_pixel,
        ),
        returning: None,
      )
    DrawingMoved(across, down) ->
      look_at(model, viewport.move(model.viewport, sheet, across, down))
    DrawingZoomed(factor, fixed) ->
      look_at(model, viewport.zoom(model.viewport, sheet, factor, fixed))
    ZoomButtonPressed(factor) -> {
      let middle = viewport.centre(model.viewport, sheet)
      look_at(model, viewport.zoom(model.viewport, sheet, factor, middle))
    }
    ViewReset -> {
      let start = Return(model.turned, model.viewport, 0.0)
      case model.reduced_motion {
        True -> return(model, start, 1.0)
        False -> Model(..model, returning: Some(start))
      }
    }
  }
}

/// Moving or zooming by hand stops a reset that is still running.
fn look_at(model: Model, viewport: Viewport) -> Model {
  Model(..model, viewport:, returning: None)
}

fn return(model: Model, start: Return, done: Float) -> Model {
  case done >=. 1.0 {
    True ->
      Model(
        ..model,
        turned: rotation.facing,
        viewport: viewport.whole_sheet,
        returning: None,
      )
    False -> {
      let amount = smooth(done)
      Model(
        ..model,
        turned: rotation.share(start.turned, 1.0 -. amount),
        viewport: viewport.widen(start.viewport, amount),
        returning: Some(Return(..start, done:)),
      )
    }
  }
}

fn change_winding(model: Model, winding: Winding) -> Model {
  let is_present = list.contains(parts.removal_order(winding), _)
  Model(
    ..model,
    winding:,
    progress: parts.convert_progress(model.progress, winding),
    journey: None,
    selected: option.then(model.selected, fn(part) {
      case is_present(part) {
        True -> Some(part)
        False -> None
      }
    }),
  )
}

fn toggle(selected: Option(Part), part: Part) -> Option(Part) {
  case selected == Some(part) {
    True -> None
    False -> Some(part)
  }
}

/// A slider at a whole number reports "3" rather than "3.0", which is an Int.
fn parse_progress(value: String, winding: Winding) -> Result(Float, Nil) {
  float.parse(value)
  |> result.lazy_or(fn() { int.parse(value) |> result.map(int.to_float) })
  |> result.map(within_steps(_, winding))
}

fn within_steps(step: Float, winding: Winding) -> Float {
  float.clamp(step, min: 0.0, max: int.to_float(parts.steps(winding)))
}

/// Starts the animation towards a step, or jumps there if the reader prefers
/// reduced motion.
fn travel(model: Model, step: Float) -> Model {
  let step = within_steps(step, model.winding)
  case model.reduced_motion {
    True -> Model(..model, progress: step, journey: None)
    False -> Model(..model, journey: Some(Journey(model.progress, step, 0.0)))
  }
}

fn advance(model: Model, stamp: Float, local_time: Float) -> Model {
  let elapsed =
    float.clamp(stamp -. model.last_frame, min: 0.0, max: longest_frame)
  let #(progress, journey) = case model.journey {
    Some(journey) -> continue(journey, elapsed)
    None -> #(model.progress, None)
  }
  let model = case model.returning {
    Some(start) -> return(model, start, start.done +. elapsed /. return_time)
    None -> model
  }
  Model(
    ..model,
    last_frame: stamp,
    seconds: clock.advance(model.seconds, model.speed, elapsed, local_time),
    progress:,
    journey:,
  )
}

/// The movement starts and ends gently.
pub fn continue(journey: Journey, elapsed: Float) -> #(Float, Option(Journey)) {
  let Journey(from:, to:, done:) = journey
  let duration =
    seconds_to_start +. seconds_per_step *. float.absolute_value(to -. from)
  let done = done +. elapsed /. duration
  case done >=. 1.0 {
    True -> #(to, None)
    False -> #(mix(from, to, smooth(done)), Some(Journey(from:, to:, done:)))
  }
}

fn is_view_changed(model: Model) -> Bool {
  viewport.is_zoomed(model.viewport) || model.turned != rotation.facing
}

fn view(model: Model) -> Element(Message) {
  let scene =
    scene.scene(
      model.format,
      Disassembly(model.winding, model.progress),
      train.motion(model.seconds),
      model.turned,
      model.selected,
    )
  let events =
    controls.Events(
      on_slide: SliderMoved,
      on_travel: TravelRequested,
      on_speed: SpeedChosen,
    )
  html.main([class("sheet")], [
    html.h1([], [text("Components of a mechanical watch")]),
    html.div([class("drawing")], [
      stage.view(scene, model.viewport, model.train_only, PartSelected),
      html.div([class("toolbar")], [
        controls.winding_switch(model.winding, WindingChosen),
        controls.train_only(model.train_only, TrainOnlyChosen),
      ]),
      view_buttons.view(
        model.viewport,
        is_view_changed(model),
        ZoomButtonPressed,
        ViewReset,
      ),
    ]),
    controls.view(model.winding, model.progress, model.speed, events),
    notes.view(model.winding, model.selected, PartSelected),
    footer.view(),
  ])
}
