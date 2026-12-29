import gleam/float
import gleam/list
import maths/geometry.{angle_of, cos, sin}

pub type Vector {
  Vector(x: Float, y: Float, z: Float)
}

/// Three directions at right angles, measured on the watch: the ones that
/// currently point right on the screen, down the screen, and towards the reader.
pub type Rotation {
  Rotation(right: Vector, down: Vector, towards: Vector)
}

pub const facing =
  Rotation(
    right: Vector(1.0, 0.0, 0.0),
    down: Vector(0.0, 1.0, 0.0),
    towards: Vector(0.0, 0.0, 1.0),
  )

pub fn dot(a: Vector, b: Vector) -> Float {
  a.x *. b.x +. a.y *. b.y +. a.z *. b.z
}

fn blend(a: Vector, a_share: Float, b: Vector, b_share: Float) -> Vector {
  Vector(
    a.x *. a_share +. b.x *. b_share,
    a.y *. a_share +. b.y *. b_share,
    a.z *. a_share +. b.z *. b_share,
  )
}

/// Turns the watch as a hand on its front would, by an angle in radians
/// across the screen and then down it.
pub fn turn(rotation: Rotation, across: Float, down: Float) -> Rotation {
  let Rotation(right: r, down: d, towards: t) = rotation
  let right = blend(r, cos(across), t, sin(across))
  let t = blend(t, cos(across), r, 0.0 -. sin(across))
  Rotation(
    right:,
    down: blend(d, cos(down), t, sin(down)),
    towards: blend(t, cos(down), d, 0.0 -. sin(down)),
  )
}

pub fn then(first: Rotation, second: Rotation) -> Rotation {
  let apply = fn(v: Vector) {
    blend(first.right, v.x, first.down, v.y)
    |> blend(1.0, first.towards, v.z)
  }
  Rotation(
    right: apply(second.right),
    down: apply(second.down),
    towards: apply(second.towards),
  )
}

/// A share of a rotation, from 0 for none of it to 1 for all of it. It follows
/// the shortest way round, so the watch never tumbles on its way back.
pub fn share(rotation: Rotation, amount: Float) -> Rotation {
  let Rotation(right: r, down: d, towards: t) = rotation
  let twist = Vector(t.y -. d.z, r.z -. t.x, d.x -. r.y)
  let size = length(twist)
  let axis = case size >. 0.000001 {
    True -> blend(twist, 1.0 /. size, twist, 0.0)
    False -> half_turn_axis(rotation)
  }
  about(axis, amount *. angle_of(r.x +. d.y +. t.z -. 1.0, size))
}

/// After exactly half a turn the twist is zero. The rows of the rotation, each
/// added to its starting direction, then point along the axis instead. Some of
/// them can be zero, so the longest is used.
fn half_turn_axis(rotation: Rotation) -> Vector {
  let across = blend(rotation.right, 1.0, facing.right, 1.0)
  let longest =
    [
      blend(rotation.down, 1.0, facing.down, 1.0),
      blend(rotation.towards, 1.0, facing.towards, 1.0),
    ]
    |> list.fold(across, fn(a, b) {
      case length(b) >. length(a) {
        True -> b
        False -> a
      }
    })
  blend(longest, 1.0 /. length(longest), longest, 0.0)
}

fn about(axis: Vector, angle: Float) -> Rotation {
  let Vector(x:, y:, z:) = axis
  let row = fn(start: Vector, along: Float, side: Vector) {
    blend(start, cos(angle), axis, along *. { 1.0 -. cos(angle) })
    |> blend(1.0, side, sin(angle))
  }
  Rotation(
    right: row(facing.right, x, Vector(0.0, 0.0 -. z, y)),
    down: row(facing.down, y, Vector(z, 0.0, 0.0 -. x)),
    towards: row(facing.towards, z, Vector(0.0 -. y, x, 0.0)),
  )
}

fn length(v: Vector) -> Float {
  let assert Ok(length) = float.square_root(dot(v, v))
  length
}
