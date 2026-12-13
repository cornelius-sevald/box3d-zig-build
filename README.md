# Box3D

This is the [Box3D](https://box2d.org/documentation3d/) physics engine packaged for the Zig build system.

Tested with Zig 0.16.0 and 0.17.1.

## Usage

Add the dependency to your build.zig.zon:

```shell
zig fetch --save git+https://github.com/cornelius-sevald/box3d-zig-build
```

Use the dependency in your build.zig:

```zig
pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const box3d = b.dependency("box3d", .{
        .target = target,
        .optimize = optimize,
    });
    const box3d_lib = box3d.artifact("box3d");

    const exe = b.addExecutable(.{
        // ...
    });
    exe.root_module.linkLibrary(box3d_lib);

    // Zig 0.17 removed @cImport, so translate the C headers into a module.
    const b3 = b.addTranslateC(.{
        .root_source_file = box3d_lib.getEmittedIncludeTree().path(b, "box3d/box3d.h"),
        .target = target,
        .optimize = optimize,
    });
    exe.root_module.addImport("box3d", b3.createModule());

    // ...
}
```

Import and use the library:

```zig
const b3 = @import("box3d");

pub fn main() void {
    var worldDef = b3.b3DefaultWorldDef();
    const worldId = b3.b3CreateWorld(&worldDef);
    defer b3.b3DestroyWorld(worldId);
    // ...
}
```

## Examples

This build script can also run the official examples. From this repository run:

```shell
zig build -Dtest run
```

Note that this requires you to have OpenGL, X11 and GTK3 installed on your system.

## Acknowledgements

Thanks to Erin Catto for making Box3D, and thanks to Stevie Hryciw for packaging [Box2D](https://github.com/allyourcodebase/box2d) for AYC.
