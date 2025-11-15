const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const dbus = b.addTranslateC(.{
        .root_source_file = b.path("include/dbus.h"),
        .target = target,
        .optimize = optimize,
    });

    const wrapper = b.addModule("wrapper", .{
        .root_source_file = b.path("src/wrapper.zig"),
        .target = target,
        .optimize = optimize,
        .imports = &.{
            .{ .name = "dbus", .module = dbus.createModule() },
        },
    });
    wrapper.linkSystemLibrary("dbus-1", .{});

    _ = b.addModule("dbus", .{
        .root_source_file = b.path("src/dbus.zig"),
        .target = target,
        .optimize = optimize,
    });

    const test_step = b.step("test", "Run tests");

    const zig_dbus_tests = b.addTest(.{
        .root_module = b.createModule(.{
            .optimize = optimize,
            .target = target,
            .root_source_file = b.path("src/dbus.zig"),
            .imports = &.{
                .{ .name = "c", .module = wrapper },
            },
        }),
    });
    const wrapper_tests = b.addTest(.{
        .root_module = wrapper,
    });

    const run_zig_dbus_tests = b.addRunArtifact(zig_dbus_tests);
    const run_wrapper_tests = b.addRunArtifact(wrapper_tests);

    test_step.dependOn(&run_zig_dbus_tests.step);
    test_step.dependOn(&run_wrapper_tests.step);
}
