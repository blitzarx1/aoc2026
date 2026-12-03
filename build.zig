const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const lib = b.addModule("lib", .{
        .root_source_file = b.path("src/lib.zig"),
        .target = target,
    });
    const lib_tests = b.addTest(.{ .root_module = lib });

    const day1 = b.addExecutable(.{
        .name = "day1",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/day1/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "lib", .module = lib },
            },
        }),
    });
    b.installArtifact(day1);
    const day1_tests = b.addTest(.{ .root_module = day1.root_module });

    const day2 = b.addExecutable(.{
        .name = "day2",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/day2/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "lib", .module = lib },
            },
        }),
    });
    b.installArtifact(day2);
    const day2_tests = b.addTest(.{ .root_module = day2.root_module });

    const day3 = b.addExecutable(.{
        .name = "day3",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/day3/main.zig"),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "lib", .module = lib },
            },
        }),
    });
    b.installArtifact(day3);
    const day3_tests = b.addTest(.{ .root_module = day3.root_module });

    const test_step = b.step("test", "Run all tests");
    test_step.dependOn(&b.addRunArtifact(lib_tests).step);    
    test_step.dependOn(&b.addRunArtifact(day1_tests).step);
    test_step.dependOn(&b.addRunArtifact(day2_tests).step);
    test_step.dependOn(&b.addRunArtifact(day3_tests).step);    
}
