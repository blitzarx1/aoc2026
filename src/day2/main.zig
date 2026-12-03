const std = @import("std");
const lib = @import("lib");

const expect = std.testing.expect;
const print = std.debug.print;

const inputPath = "src/day2/input.txt";
const colorsCycle = [6]u8{ 'r', 'o', 'y', 'g', 'b', 'v' };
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
        1...std.math.maxInt(isize) => diff, // basic scenario
        -std.math.maxInt(isize)...-1 => @as(isize, colorsCycle.len) + diff, // need to wrap around
        0 => @as(isize, colorsCycle.len), // full loop
        else => -1,
    };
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

fn getMaxDistIdx(start: u8, options: []const u8) isize {
    var maxDist: isize = -1;
    var maxDistIdx: isize = -1;
    for (options, 0..) |option, i| {
        const currDist = dist(start, option);
        if (currDist > maxDist) {
            maxDist = currDist;
            maxDistIdx = @intCast(i);
        }
    }

    return maxDistIdx;
}

/// Reorders `path` in place and returns it.
fn getMaxDistPath(path: []u8) []u8 {
    var start: u8 = initialPos;
    for (0..path.len) |i| {
        const maxDistIdx = getMaxDistIdx(start, path[i..]);
        if (maxDistIdx < 0) continue;

        const offset: usize = @intCast(maxDistIdx);
        const idx = offset + i;

        const maxEl: u8 = path[idx];
        const el: u8 = path[i];

        path[idx] = el;
        path[i] = maxEl;

        start = maxEl;
    }

    return path;
}

pub fn main(init: std.process.Init) !void {
    const rawFileContent = try lib.readInputFile(init, inputPath);
    defer init.gpa.free(rawFileContent);
    const input: []u8 = @constCast(std.mem.trim(u8, rawFileContent, " \n"));

    const maximizedPath = getMaxDistPath(input);
    print("Possible max dist: {d}\n", .{computeTravelDist(maximizedPath)});
}

test "getMaxDistPath" {
    var t1 = "vrvbvg".*;
    try expect(std.mem.eql(u8, getMaxDistPath(&t1), "rvvvbg"));

    var t2 = "groovyyoyo".*;
    try expect(computeTravelDist(getMaxDistPath(&t2)) == 55);

    var t3 = "roygbvroygbvroygbv".*;
    try expect(computeTravelDist(getMaxDistPath(&t3)) == 103);
}

test "getMaxDistIdx" {
    try expect(getMaxDistIdx('o', "gb") == 1);
    try expect(getMaxDistIdx('o', "ygbo") == 3);
    try expect(getMaxDistIdx('o', "") == -1);
}

test "dist" {
    try expect(dist('v', 'o') == 2);
    try expect(dist('v', 'v') == colorsCycle.len);
    try expect(dist('v', '0') == -1);
}

test "computeTravelDist" {
    try expect(computeTravelDist("obbvb") == 16);
    try expect(computeTravelDist("roygbv") == 11);
    try expect(computeTravelDist("vbgyor") == 30);
    try expect(computeTravelDist("vvvvvv") == 35);
}
