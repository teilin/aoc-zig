const std = @import("std");

pub fn solve(gpa: std.mem.Allocator) !void {
    const input = @embedFile("./data/day01.txt");

    var lines = std.mem.splitScalar(u8, input, '\n');
    var counts = try countIds(gpa, &lines);
    defer counts.deinit(gpa);

    std.debug.print("Part 1 (most common):  {d}\n", .{top3Product(&counts, .most)});
    std.debug.print("Part 2 (least common): {d}\n", .{top3Product(&counts, .least)});
}

const Entry = struct { id: u64, count: usize };
const Order = enum { most, least };

fn countIds(gpa: std.mem.Allocator, it: anytype) !std.AutoHashMapUnmanaged(u64, usize) {
    var counts: std.AutoHashMapUnmanaged(u64, usize) = .empty;
    errdefer counts.deinit(gpa);

    while (it.next()) |line| {
        const s = std.mem.trim(u8, line, " \r\t");
        if (s.len == 0) continue;
        const id = try std.fmt.parseInt(u64, s, 10);
        const gop = try counts.getOrPut(gpa, id);
        if (!gop.found_existing) gop.value_ptr.* = 0;
        gop.value_ptr.* += 1;
    }
    return counts;
}

fn top3Product(counts: *const std.AutoHashMapUnmanaged(u64, usize), comptime order: Order) u64 {
    const worst: usize = if (order == .most) 0 else std.math.maxInt(usize);
    var top: [3]Entry = @splat(.{ .id = 1, .count = worst });

    var map_it = counts.iterator();
    while (map_it.next()) |kv| {
        var e: Entry = .{ .id = kv.key_ptr.*, .count = kv.value_ptr.* };
        for (&top) |*slot| {
            const better = switch (order) {
                .most => e.count > slot.count,
                .least => e.count < slot.count,
            };
            if (better) std.mem.swap(Entry, slot, &e);
        }
    }
    return top[0].id * top[1].id * top[2].id;
}

test "test part 1" {
    const input = 
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    var lines = std.mem.splitScalar(u8, input, '\n');
    var counts = try countIds(std.testing.allocator, &lines);
    defer counts.deinit(std.testing.allocator);

    const product = top3Product(&counts, .most);
    try std.testing.expectEqual(186276, product);
}

test "test part 2" {
    const input = 
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    var lines = std.mem.splitScalar(u8, input, '\n');
    var counts = try countIds(std.testing.allocator, &lines);
    defer counts.deinit(std.testing.allocator);

    const product = top3Product(&counts, .least);
    try std.testing.expectEqual(193050, product);
}
