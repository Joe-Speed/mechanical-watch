import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/string
import lustre/attribute.{type Attribute, attribute, class}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/element/keyed
import lustre/event
import watch/descriptions.{describe}
import watch/parts.{type Part, type Winding, Automatic, Manual}

pub fn view(
  winding: Winding,
  selected: Option(Part),
  on_select: fn(Part) -> message,
) -> Element(message) {
  html.div([class("notes")], [
    parts_list(winding, selected, on_select),
    description(winding, selected),
  ])
}

fn parts_list(
  winding: Winding,
  selected: Option(Part),
  on_select: fn(Part) -> message,
) -> Element(message) {
  fading([class("parts")], string.inspect(winding), [
    html.h2([], [text("Parts in order of removal")]),
    html.ol(
      [],
      list.map(parts.removal_order(winding), fn(part) {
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
                text(int.to_string(parts.number(part, winding))),
              ]),
              text(describe(part).name),
            ],
          ),
        ])
      }),
    ),
  ])
}

fn description(winding: Winding, selected: Option(Part)) -> Element(message) {
  let #(heading, paragraphs) = case selected {
    Some(part) -> {
      let words = describe(part)
      #(words.name, [words.purpose, words.detail])
    }
    None -> #("How the watch works", [
      winding_method(winding),
      "The mainspring turns the barrel. The barrel drives the centre, third, fourth and escape wheels in turn, and each wheel turns faster than the one before it.",
      "The pallet fork and the balance release the escape wheel one step at a time. The balance swings at a steady rate, so the hands also move at a steady rate.",
      "Drag the drawing to turn the watch, and pinch to enlarge it. Select a part in the drawing or in the list to read its description.",
    ])
  }
  fading(
    [class("description"), attribute("aria-live", "polite")],
    string.concat(paragraphs),
    [
      html.h2([], [text(heading)]),
      ..list.map(paragraphs, fn(paragraph) { html.p([], [text(paragraph)]) })
    ],
  )
}

/// A new key makes a new element, which restarts the fade.
fn fading(
  attributes: List(Attribute(message)),
  key: String,
  content: List(Element(message)),
) -> Element(message) {
  keyed.element("section", attributes, [
    #(key, html.div([class("words")], content)),
  ])
}

fn winding_method(winding: Winding) -> String {
  case winding {
    Manual -> "A manual watch is wound by turning the crown."
    Automatic ->
      "An automatic watch is wound by a rotor that swings as the wrist moves. It can also be wound by turning the crown."
  }
}
