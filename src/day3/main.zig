//! Part 1: find all squares in the provided map
//! ---------------------------------------------
//! For example maps with 2 squares:
//! 
//! #..#
//! .##.
//! .##.
//! #..#
//! 
//! #...#
//! .....
//! ..#.#
//! .....
//! #.#.#
//! 
//! #...#..
//! .......
//! ..#...#
//! #...#..
//! .......
//! .......
//! ..#...#
//! 
//! 5 squares map:
//!
//! #.#.#
//! .....
//! #.#.#
//! .....
//! #.#.#
//!
//! Solution:
//! Identify square by top left corner and size.
//! Iterate all positions assuming it is the top left corner of possible square. Iterate all possible square sizes for a position.
//! Check if square contains the required symbol '#' in its corners -> it it does - increment counter.
//! 
//! Part 2: find all squares in the provided map including roated ones
//! ------------------------------------------------------------------
//! For example these are also counts as valid squares now:
//!
//! .#...
//! ....#
//! .....
//! #....
//! ...#.
//! 
//! ..#..
//! .....
//! #...#
//! .....
//! ..#..
//! 
//! ....#..
//! .......
//! #......
//! .......
//! ......#
//! .......
//! ..#....
//!
//! Solution:
//! Same as part 1 but for every position (top left corner) and every size do additiona iterationl for squares with corners which are equaly distant from the current base square corners and lie on its sides.
//!
//! This approach guarantees that the found squares are the real squares as there sides are the hypotenuses of the equal right triangles with right the corresponding right corner of the base square.

const std = @import("std");
const lib = @import("lib");

const print = std.debug.print;
const expect = std.testing.expect;

const inputPath = "src/day3/input.txt";
const symbol = '#';

fn hasSymbol(world: []const[]const u8, x: usize, y: usize) bool {
    if (!(y < world.len and x < world[0].len)) return false;
    if (world[y][x] != symbol) return false;

    return true;
}

fn hasSquare(world: []const[]const u8, topLeftX: usize, topLeftY: usize, size: usize) bool {
    // check top left
    if (!hasSymbol(world, topLeftX, topLeftY)) return false;
    
    // check top right
    const topRightY = topLeftY;
    const topRightX = topLeftX + size;
    if (!hasSymbol(world, topRightX, topRightY)) return false;

    // check down left
    const downLeftY = topLeftY + size;
    const downLeftX = topLeftX;
    if (!hasSymbol(world, downLeftX, downLeftY)) return false;

    // check down right
    const downRightY = topLeftY + size;
    const downRightX = topLeftX + size;
    if (!hasSymbol(world, downRightX, downRightY)) return false;

    return true;
}

fn getWorld(allocator: std.mem.Allocator, input: []const u8) ![]const[]const u8 {
    var lines: std.ArrayList([]const u8) = .empty;
    defer lines.deinit(allocator);

    var linesIter = std.mem.splitSequence(u8, input, "\n");
    var lineContainer = linesIter.next();
    while (lineContainer != null) {
        const line: []const u8 = lineContainer orelse &.{};
       
        try lines.append(allocator, line);

        lineContainer = linesIter.next();
    }

    return try lines.toOwnedSlice(allocator);
}

fn countSquares(allocator: std.mem.Allocator, input: []const u8) !usize {
    const world = try getWorld(allocator, input);
    defer allocator.free(world);

    var squaresNum: usize = 0;
    const size: usize = @min(world.len, world[0].len);
    for (0..world.len) |y| {
        for (0..world[0].len) |x| {
            for (1..size) |currSize| {
                if (hasSquare(world, x, y, currSize)) squaresNum +=1;                
            }
        }
    }

    return squaresNum;
}

fn hasRotatedSquare(world: []const[]const u8, baseTopLeftX: usize, baseTopLeftY: usize, baseSize: usize, size: usize)  bool {
    if (size == 0 or size >= baseSize) return false;

    // top left
    // +-x-+
    // |   |
    // |   |
    // |   |    
    // +---+
    const topLeftX = baseTopLeftX + size;
    const topLeftY = baseTopLeftY;
    if (!hasSymbol(world, topLeftX, topLeftY)) return false;

    // top right
    // +---+
    // |   |
    // |   x
    // |   |    
    // +---+
    const topRightX = baseTopLeftX + baseSize;
    const topRightY = baseTopLeftY + size;
    if (!hasSymbol(world, topRightX, topRightY)) return false;

    // down left
    // +---+
    // |   |
    // x   |
    // |   |    
    // +---+    
    const downLeftX = baseTopLeftX;
    const downLeftY = baseTopLeftY + baseSize - size;
    if (!hasSymbol(world, downLeftX, downLeftY)) return false;

    // down right
    // +---+
    // |   |
    // |   |
    // |   |    
    // +-x-+    
    const downRightX = baseTopLeftX + baseSize - size;
    const downRightY = baseTopLeftY + baseSize;
    if (!hasSymbol(world, downRightX, downRightY)) return false;

    return true;
}

fn countAllSquares(allocator: std.mem.Allocator, input: []const u8) !usize {
    const world = try getWorld(allocator, input);
    defer allocator.free(world);

    var squaresNum: usize = 0;
    const size: usize = @min(world.len, world[0].len);
    for (0..world.len) |y| {
        for (0..world[0].len) |x| {
            for (1..size) |currSize| {
                if (hasSquare(world, x, y, currSize)) squaresNum +=1;

                for (1..currSize) |currSubSize| {
                    if (hasRotatedSquare(world, x, y, currSize, currSubSize)) squaresNum += 1;
                }
            }
        }
    }

    return squaresNum;
}

pub fn main(init: std.process.Init) !void {
    const allocator = init.gpa;
    
    const rawFileContent = try lib.readInputFile(init, inputPath);
    defer allocator.free(rawFileContent);
    const input: []u8 = @constCast(std.mem.trim(u8, rawFileContent, " \n"));

    const squares = try countSquares(allocator, input);
    const allSquares = try countAllSquares(allocator, input);

    print("Found {d} squares and {d} including rotated squares.\n", .{squares, allSquares});
}

test "hasSymbol" {
    const world: []const[]const u8 = &.{
        "..#",
        ".#.",
        "..#",
    };

    try expect(hasSymbol(world, 2,0));
    try expect(!hasSymbol(world, 0,0));
}

test "hasSquare" {
    const world: []const[]const u8 = &. {
        "#...#..",
        ".......",
        "..#...#",
        ".......",
        "#...#..",
        ".......",
        "..#...#",
    };

    try expect(hasSquare(world, 0, 0, 4));
    try expect(!hasSquare(world, 4, 0, 4));
    try expect(hasSquare(world, 2, 2, 4));
}

test "countSquares" {
    const allocator = std.testing.allocator;

    const input2: []const u8 =
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ;
    try expect((try countSquares(allocator, input2)) == 2);

    const input5: []const u8 =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try expect((try countSquares(allocator, input5)) == 5);

    const input30: []const u8 =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;
    try expect((try countSquares(allocator, input30)) == 30);    
}

test "hasRotatedSquare" {
    const world: []const[]const u8 = &.{
        "....#..",
        ".......",
        "#......",
        ".......",
        "......#",
        ".......",
        "..#....",
    };

    try expect(hasRotatedSquare(world, 0, 0, 6, 4));
}

test "counAllSquares" {
    const allocator = std.testing.allocator;

    const input196: []const u8 =
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ;
    try expect((try countAllSquares(allocator, input196)) == 196);    

}
