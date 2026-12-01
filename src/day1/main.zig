const std = @import("std");
const lib = @import("lib");

const print = std.debug.print;

pub fn main(init: std.process.Init) !void {
    const input = try lib.readInputFile(init, "src/day1/input.txt");
    defer init.gpa.free(input);

    var map: std.StringHashMap(i32) = .init(init.gpa);
    defer map.deinit();

    var elems = std.mem.splitAny(u8, input, "\n");
    while (elems.next()) |el| {
        if (el.len == 0) continue;
        
        const vPtrOrNull = map.getPtr(el);
        if (vPtrOrNull) |vPtr| {
            // increment existing val
            vPtr.* += 1;
        } else {
            // add new key
            try map.put(el, 1);
        }
    }

    var top3: [3][]const u8 = std.mem.zeroes([3][]const u8);
    var entries = map.iterator();
    while (entries.next()) |entry| {
        const val = entry.value_ptr.*;
        const key = entry.key_ptr.*;
        
        for (top3, 0..) |maxKey, i| {
            const minVal = map.get(maxKey) orelse std.math.maxInt(i32);
            
            if (minVal > val) {
                top3[i] = key;
                print("{d} > {d} -> New top {d} = {s}: {d}\n", .{ val, minVal, i+1, key, val });

                var j = i+1;
                var oldMaxKey = maxKey;
                while (j < 3) {
                    const tmp = top3[j];
                    top3[j] = oldMaxKey;
                    const oldMaxVal = map.get(oldMaxKey) orelse std.math.maxInt(i32);

                    if (std.mem.eql(u8, oldMaxKey, "")) break;
                    
                    print("Replace top {d} = {s}: {d}\n", .{ j+1, oldMaxKey,  oldMaxVal});

                    oldMaxKey = tmp;
                    j+=1;
                }

                break;
            }
        }        
    }
    
    var result: i32 = 1;
    for (top3) |key| {
        result *= try std.fmt.parseInt(i32, key, 10);
    }
        
    print("Final result: {d}", .{result});
}
