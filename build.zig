const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const box3d_dep = b.dependency("box3d", .{});

    const box3d_mod = b.addModule("box3d", .{
        .target = target,
        .optimize = optimize,
        .link_libc = true,
    });
    box3d_mod.addIncludePath(box3d_dep.path("include"));
    box3d_mod.addCSourceFiles(.{
        .root = box3d_dep.path("src"),
        .flags = &.{
            "-std=gnu17",
        },
        .files = &.{
            "aabb.c",
            "arena_allocator.c",
            "bitset.c",
            "block_allocator.c",
            "body.c",
            "broad_phase.c",
            "capsule.c",
            "compound.c",
            "constraint_graph.c",
            "contact.c",
            "contact_solver.c",
            "convex_manifold.c",
            "core.c",
            "distance.c",
            "distance_joint.c",
            "dynamic_tree.c",
            "height_field.c",
            "hull.c",
            "id_pool.c",
            "island.c",
            "joint.c",
            "manifold.c",
            "math_functions.c",
            "mesh.c",
            "mesh_contact.c",
            "motor_joint.c",
            "mover.c",
            "name_cache.c",
            "parallel_for.c",
            "parallel_joint.c",
            "physics_world.c",
            "prismatic_joint.c",
            "recording.c",
            "recording_replay.c",
            "revolute_joint.c",
            "scheduler.c",
            "sensor.c",
            "shape.c",
            "simd.c",
            "solver.c",
            "solver_set.c",
            "sphere.c",
            "spherical_joint.c",
            "table.c",
            "timer.c",
            "triangle_manifold.c",
            "types.c",
            "weld_joint.c",
            "wheel_joint.c",
            "world_snapshot.c",
        },
    });

    const box3d_lib = b.addLibrary(.{
        .name = "box3d",
        .root_module = box3d_mod,
    });
    box3d_lib.installHeadersDirectory(box3d_dep.path("include"), "", .{});
    b.installArtifact(box3d_lib);

    // With the testing option, we also compile the samples.
    const testing = b.option(bool, "test", "Enable test applications (examples, benchmarks)") orelse false;
    if (!testing) return;

    const sokol_backend = .glcore;
    const nfd_backend = .gtk;

    const imgui_dep = b.lazyDependency("imgui", .{
        .target = target,
        .optimize = optimize,
    }) orelse return;
    const implot_dep = b.lazyDependency("implot", .{
        .target = target,
        .optimize = optimize,
    }) orelse return;
    const nfd_dep = b.lazyDependency("nfd", .{
        .target = target,
        .optimize = optimize,
    }) orelse return;

    const samples_mod = b.createModule(.{
        .target = target,
        .optimize = optimize,
        .link_libcpp = true,
    });
    samples_mod.linkLibrary(box3d_lib);
    samples_mod.addIncludePath(box3d_dep.path("shared"));
    samples_mod.addIncludePath(box3d_dep.path("extern/sokol"));
    samples_mod.addIncludePath(box3d_dep.path("samples"));
    samples_mod.addIncludePath(box3d_dep.path("samples/shaders/generated"));

    if (target.result.os.tag != .linux) {
        @panic("Compiling samples on non-linux platforms not supported");
    }

    samples_mod.linkSystemLibrary("gl", .{});
    samples_mod.linkSystemLibrary("X11", .{});
    samples_mod.linkSystemLibrary("Xi", .{});
    samples_mod.linkSystemLibrary("Xcursor", .{});

    // Samples C++ source files
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-DIMGUI_DISABLE_OBSOLETE_FUNCTIONS",
            "-std=c++20",
            switch (sokol_backend) {
                .glcore => "-DSOKOL_GLCORE",
                else => undefined,
            },
        },
        .root = box3d_dep.path("samples"),
        .files = &.{
            "host/camera.cpp",
            "host/gui.cpp",
            "host/imgui_impl.cpp",
            "main.cpp",
            "mesh_loader.cpp",
            "mover.cpp",
            "sample.cpp",
            "sample_benchmark.cpp",
            "sample_bodies.cpp",
            "sample_character.cpp",
            "sample_collision.cpp",
            "sample_compound.cpp",
            "sample_continuous.cpp",
            "sample_determinism.cpp",
            "sample_events.cpp",
            "sample_geometry.cpp",
            "sample_issues.cpp",
            "sample_joint.cpp",
            "sample_manifold.cpp",
            "sample_mesh.cpp",
            "sample_ragdoll.cpp",
            "sample_replay.cpp",
            "sample_robustness.cpp",
            "sample_shapes.cpp",
            "sample_stacking.cpp",
            "sample_tree.cpp",
            "sample_world.cpp",
        },
    });
    // Samples C source files
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-DIMGUI_DISABLE_OBSOLETE_FUNCTIONS",
            "-std=gnu17",
            switch (sokol_backend) {
                .glcore => "-DSOKOL_GLCORE",
                else => undefined,
            },
        },
        .root = box3d_dep.path("samples"),
        .files = &.{
            "gfx/arena.c",
            "gfx/debug_adapter.c",
            "gfx/debug_shapes.c",
            "gfx/draw.c",
            "gfx/edges.c",
            "gfx/fonts.c",
            "gfx/geometry_registry.c",
            "gfx/gtao.c",
            "gfx/highlight_mask.c",
            "gfx/highlight_outline.c",
            "gfx/highlight_target.c",
            "gfx/ibl.c",
            "gfx/overlay.c",
            "gfx/renderer.c",
            "gfx/scene_target.c",
            "gfx/shadow.c",
            "gfx/sky.c",
            "gfx/sokol_impl.c",
            "gfx/text.c",
            "gfx/tone_map.c",
            "gfx/world_text.c",
            "host/sokol_app_impl.c",
        },
    });
    // Shared C files
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-std=gnu17",
        },
        .root = box3d_dep.path("shared"),
        .files = &.{
            "benchmarks.c",
            "determinism.c",
            "human.c",
            "overflow_color.c",
            "stability.c",
            "utils.c",
        },
    });
    // Library dependencies
    //   ImGui
    samples_mod.addIncludePath(imgui_dep.path("."));
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-DIMGUI_DISABLE_OBSOLETE_FUNCTIONS",
            "-std=c++20",
        },
        .root = imgui_dep.path("."),
        .files = &.{
            "imgui.cpp",
            "imgui_draw.cpp",
            "imgui_tables.cpp",
            "imgui_widgets.cpp",
            "imgui_demo.cpp",
        },
    });
    //   ImPlot
    samples_mod.addIncludePath(implot_dep.path("."));
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-std=c++20",
        },
        .root = implot_dep.path("."),
        .files = &.{
            "implot.cpp",
            "implot_items.cpp",
            "implot_demo.cpp",
        },
    });
    //   nfd
    samples_mod.addIncludePath(nfd_dep.path("src/include"));
    samples_mod.addCSourceFiles(.{
        .flags = &.{
            "-std=c++20",
        },
        .root = nfd_dep.path("src"),
        .files = &.{
            switch (nfd_backend) {
                .gtk => "nfd_gtk.cpp",
                else => undefined,
            },
        },
    });
    switch (nfd_backend) {
        .gtk => samples_mod.linkSystemLibrary("gtk+-3.0", .{}),
        else => undefined,
    }

    const samples_exe = b.addExecutable(.{
        .name = "samples",
        .root_module = samples_mod,
    });

    b.installArtifact(samples_exe);
    b.installDirectory(.{
        .install_dir = .prefix,
        .install_subdir = "samples/shaders",
        .source_dir = box3d_dep.path("samples/shaders"),
    });

    const run_cmd = b.addRunArtifact(samples_exe);
    run_cmd.step.dependOn(b.getInstallStep());
    // Zig 0.17 removed `Build.args` in favor of `addPassthruArgs`.
    if (@hasDecl(std.Build.Step.Run, "addPassthruArgs")) {
        run_cmd.addPassthruArgs();
    } else if (b.args) |args| {
        run_cmd.addArgs(args);
    }
    // TODO: don't hardcode prefix
    run_cmd.setCwd(b.path("zig-out"));

    const run_step = b.step("run", "Run example application");
    run_step.dependOn(&run_cmd.step);
}
