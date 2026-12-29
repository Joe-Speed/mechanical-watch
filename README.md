# Mechanical Watch

An interactive exploded drawing of a manual or automatic mechanical watch.

[![Test and deploy](https://github.com/Joe-Speed/mechanical-watch/actions/workflows/pages.yml/badge.svg)](https://github.com/Joe-Speed/mechanical-watch/actions/workflows/pages.yml)

**[Open the drawing](https://joe-speed.github.io/mechanical-watch/)**

[![Exploded drawing of a mechanical watch with 17 numbered parts](docs/watch.png)](https://joe-speed.github.io/mechanical-watch/)

The drawing separates the watch into its parts in the order in which they are removed, and describes each one. A manual watch has 17 parts. The automatic version adds a rotor, a bridge and the winding wheels. It can be turned to any angle and enlarged. The wheels turn at the correct ratios for a movement of 18,000 beats an hour, and the hands show the local time.

It is written in [Gleam](https://gleam.run) with [Lustre](https://hexdocs.pm/lustre) and drawn in SVG. It does not use a 3D library.

## Controls

| Action | Mouse or trackpad | Touch screen |
|---|---|---|
| Turn | Drag, or use the arrow keys | Drag |
| Enlarge | Pinch, or scroll with Ctrl or Cmd | Pinch |
| Move | Drag with Shift | Drag with two fingers |

## Development

The project requires [Gleam](https://gleam.run/getting-started/installing/) 1.19, [Node.js](https://nodejs.org) and [Bun](https://bun.sh).

```sh
gleam test    # run the tests
./build.sh    # build the site into dist/
./start.sh    # build the site and serve it at localhost:5510
```

| Folder | Contents |
|---|---|
| `src/watch` | The parts, their descriptions, the gear train and the time |
| `src/maths` | Geometry, rotation, projection and zooming |
| `src/drawing` | The drawing of each part and of the complete watch |
| `src/page` | The controls, the notes and the footer |
| `src/browser` | Gestures and the browser window |

## Accuracy

The gear ratios, the rate of the balance and the action of the escapement are correct. The shapes and spacing are simplified. The winding wheels of the automatic version have fewer stages than a real movement. The keyless works, the click and the pallet bridge are omitted.

## Licence

The code is available under the [MIT Licence](LICENSE). The typeface is [National Park](https://github.com/benhoepner/National-Park), used under the [SIL Open Font License](web/fonts/OFL.txt).
