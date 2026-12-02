const std = @import("std");

pub fn readInputFile(init: std.process.Init, path: []const u8) ![]u8 {
    const io = init.io;
    const gpa = init.gpa;

    var file = try std.Io.Dir.cwd().openFile(io, path, .{});
    defer file.close(io);

    const stat = try file.stat(io);
    const buf = try gpa.alloc(u8, stat.size);
    if (stat.size == 0) return buf;

    _ = try file.readPositionalAll(io, buf, 0);

    return buf;
}

