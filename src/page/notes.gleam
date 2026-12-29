import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import lustre/attribute.{attribute, class}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/element/keyed
import lustre/event
import watch/descriptions.{describe}
import watch/parts.{type Part}

pub fn view(
  selected: Option(Part),
  on_select: fn(Part) -> message,
) -> Element(message) {
  html.div([class("notes")], [
    parts_list(selected, on_select),
    description(selected),
  ])
}

fn parts_list(
  selected: Option(Part),
  on_select: fn(Part) -> message,
) -> Element(message) {
  html.section([class("parts")], [
    html.h2([], [text("Parts in order of removal")]),
    html.ol(
      [],
      list.map(parts.removal_order, fn(part) {
        html.li([], [
          html.button(
            [
              attribute.type_("button"),
              attribute.aria_pressed(case selected == Some(part) {
                True -> "true"
                False -> "false"
              }),
              event.on_click(on_select(part)),
            ],
            [
              html.span([class("number")], [
                text(int.to_string(parts.number(part))),
              ]),
              text(describe(part).name),
            ],
          ),
        ])
      }),
    ),
  ])
}

fn description(selected: Option(Part)) -> Element(message) {
  let #(heading, paragraphs) = case selected {
    Some(part) -> {
      let words = describe(part)
      #(words.name, [words.purpose, words.detail])
    }
    None -> #("How the watch works", [
      "The mainspring turns the barrel. The barrel drives the centre, third, fourth and escape wheels in turn, and each wheel turns faster than the one before it.",
      "The pallet fork and the balance release the escape wheel one step at a time. The balance swings at a steady rate, so the hands also move at a steady rate.",
      "Drag the drawing to turn the watch, and pinch to enlarge it. Select a part in the drawing or in the list to read its description.",
    ])
  }
  let words =
    html.div([class("words")], [
      html.h2([], [text(heading)]),
      ..list.map(paragraphs, fn(paragraph) { html.p([], [text(paragraph)]) })
    ])
  // The key makes a new element for each part, which restarts the fade.
  keyed.element(
    "section",
    [class("description"), attribute("aria-live", "polite")],
    [#(heading, words)],
  )
}
