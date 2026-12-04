const std = @import("std");

pub fn solve(_: std.mem.Allocator) !void {
    const input = @embedFile("./data/day02.txt");

    std.debug.print("Part 1 (distance): {d}\n", .{try travelDistance(input)});
    std.debug.print("Part 2 (greedy):   {d}\n", .{try greedyDistance(input)});
}

fn greedyDistance(program: []const u8) !u64 {
    var counts: [6]u64 = @splat(0);
    var remaining: u64 = 0;
    for (program) |ch| {
        if (std.ascii.isWhitespace(ch)) continue;
        counts[std.mem.indexOfScalar(u8, colors, ch) orelse return error.InvalidColor] += 1;
        remaining += 1;
    }

    var pos: u8 = 0;
    var total: u64 = 0;
    while (remaining > 0) : (remaining -= 1) {
        var d: u8 = 6;
        while (counts[(pos + d) % 6] == 0) d -= 1;
        pos = (pos + d) % 6;
        counts[pos] -= 1;
        total += d;
    }
    return total;
}

const colors = "roygbv";

fn travelDistance(program: []const u8) !u64 {
    var pos: u8 = 0; // index into `colors`
    var total: u64 = 0;

    for (program) |ch| {
        if (std.ascii.isWhitespace(ch)) continue;
        const target: u8 = @intCast(std.mem.indexOfScalar(u8, colors, ch) orelse return error.InvalidColor);
        const step = (target + 6 - pos - 1) % 6 + 1;
        total += step;
        pos = target;
    }
    return total;
}

test "example obbvb" {
    try std.testing.expectEqual(16, try travelDistance("obbvb"));
}

test "more examples" {
    try std.testing.expectEqual(11, try travelDistance("roygbv"));
    try std.testing.expectEqual(30, try travelDistance("vbgyor"));
    try std.testing.expectEqual(35, try travelDistance("vvvvvv\n"));
}

test "part 2 examples" {
    try std.testing.expectEqual(32, try greedyDistance("rybryb"));
    try std.testing.expectEqual(33, try greedyDistance("vrvbvg"));
    try std.testing.expectEqual(55, try greedyDistance("groovyyoyo"));
    try std.testing.expectEqual(103, try greedyDistance("roygbvroygbvroygbv\n"));
}
