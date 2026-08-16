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
}
