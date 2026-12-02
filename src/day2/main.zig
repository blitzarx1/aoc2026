const std = @import("std");
const lib = @import("lib");

const expect = std.testing.expect;
const print = std.debug.print;

const inputPath = "src/day2/input.txt";
const colorsCycle = [6]u8{'r', 'o', 'y', 'g', 'b', 'v'};
const initialPos = 'r';

fn getColorIndex(a: u8) isize {
    for (colorsCycle, 0..) |el, i| {
        if (a == el) {
            return @intCast(i);
        }
    }

    return -1;
}

fn dist(start: u8, end: u8) isize {
    const startIdx: isize = getColorIndex(start);
    const endIdx: isize = getColorIndex(end);

    if (startIdx == -1 or endIdx == -1) return -1;
    
    const diff: isize = getColorIndex(end) - getColorIndex(start);
    return switch (diff) {
        1...std.math.maxInt(isize) => diff,                                 // basic scenario
        -std.math.maxInt(isize)...-1 => @as(isize, colorsCycle.len) + diff, // need to wrap around
        0 => @as(isize, colorsCycle.len),                                   // full loop
        else => -1,
    };
}

test "dist" {
    try expect(dist('v', 'o') == 2);
    try expect(dist('v', 'v') == colorsCycle.len);
    try expect(dist('v', '0') == -1);
}

fn computeTravelDist(path: []const u8) usize {
    var traveledSoFar: isize = 0;
    var start: u8 = initialPos;
    for (path) |dst| {
        traveledSoFar += dist(start, dst);
        start = dst;
    }

    return @intCast(traveledSoFar);
}

test "computeTravelDist" {
    try expect(computeTravelDist("obbvb") == 16);
    try expect(computeTravelDist("roygbv") == 11);
    try expect(computeTravelDist("vbgyor") == 30);
    try expect(computeTravelDist("vvvvvv") == 35);
}

pub fn main(init: std.process.Init) !void {
    const rawInput = try lib.readInputFile(init, inputPath);
    defer init.gpa.free(rawInput);

    const input = std.mem.trim(u8, rawInput, " \n");

    print("Travelled dist: {d}\n", .{computeTravelDist(input)});
}

