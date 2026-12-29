import lustre/attribute.{attribute, class}
import lustre/element.{type Element, text}
import lustre/element/html
import lustre/element/svg
import lustre/event
import maths/viewport.{type Viewport, closest_zoom, is_zoomed}

const step = 1.5

/// `changed` is true when the reader has turned, zoomed or moved the drawing.
pub fn view(
  viewport: Viewport,
  changed: Bool,
  on_zoom: fn(Float) -> message,
  on_reset: message,
) -> Element(message) {
  let reset = case changed {
    True ->
      html.button([attribute.type_("button"), event.on_click(on_reset)], [
        text("Reset view"),
      ])
    False -> element.none()
  }
  html.div([class("view-buttons")], [
    reset,
    icon_button("Zoom out", "M3 8H13", !is_zoomed(viewport), {
      on_zoom(1.0 /. step)
    }),
    icon_button("Zoom in", "M3 8H13M8 3V13", viewport.zoom >=. closest_zoom, {
      on_zoom(step)
    }),
  ])
}

fn icon_button(
  label: String,
  icon: String,
  disabled: Bool,
  message: message,
) -> Element(message) {
  html.button(
    [
      attribute.type_("button"),
      attribute.aria_label(label),
      attribute.disabled(disabled),
      event.on_click(message),
    ],
    [
      svg.svg(
        [attribute("viewBox", "0 0 16 16"), attribute("aria-hidden", "true")],
        [
          svg.path([attribute("d", icon)]),
        ],
      ),
    ],
  )
}
