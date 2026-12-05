const std = @import("std");

pub fn solve(gpa: std.mem.Allocator) !void {
    const input = @embedFile("./data/day05.txt");

    std.debug.print("Part 1 (reachable sum): {d}\n", .{try reachableSum(gpa, input, 3)});
    std.debug.print("Part 2 (four digits):   {d}\n", .{try fourDigitSum(gpa, input)});
}

const Button = union(enum) {
    append: []const u8,
    mul: u64,
    div: u64,
    replace: struct { from: []const u8, to: []const u8 },
    oct,
    bksp,

    fn parse(label: []const u8) !Button {
        if (std.mem.eql(u8, label, "oct")) return .oct;
        if (std.mem.eql(u8, label, "bksp")) return .bksp;
        if (label.len == 0) return error.InvalidButton;
        if (label[0] == '*') return .{ .mul = try std.fmt.parseInt(u64, label[1..], 10) };
        if (label[0] == '/') return .{ .div = try std.fmt.parseInt(u64, label[1..], 10) };
        if (std.mem.indexOf(u8, label, "->")) |i| {
            return .{ .replace = .{ .from = label[0..i], .to = label[i + 2 ..] } };
        }
        _ = try std.fmt.parseInt(u64, label, 10);
        return .{ .append = label };
    }

    fn press(b: Button, value: u64) !u64 {
        var buf: [64]u8 = undefined;
        var out: [64]u8 = undefined;
        return switch (b) {
            .append => |digits| if (value == 0)
                try std.fmt.parseInt(u64, digits, 10)
            else
                try std.fmt.parseInt(u64, try std.fmt.bufPrint(&buf, "{d}{s}", .{ value, digits }), 10),
            .mul => |n| try std.math.mul(u64, value, n),
            .div => |n| value / n,
            .replace => |r| blk: {
                const s = try std.fmt.bufPrint(&buf, "{d}", .{value});
                const len = std.mem.replacementSize(u8, s, r.from, r.to);
                if (len > out.len) return error.Overflow;
                _ = std.mem.replace(u8, s, r.from, r.to, &out);
                break :blk try std.fmt.parseInt(u64, out[0..len], 10);
            },
            .oct => try std.fmt.parseInt(u64, try std.fmt.bufPrint(&buf, "{o}", .{value}), 10),
            .bksp => value / 10,
        };
    }
};

fn parseButtons(gpa: std.mem.Allocator, text: []const u8) !std.ArrayList(Button) {
    var buttons: std.ArrayList(Button) = .empty;
    errdefer buttons.deinit(gpa);

    var rest = text;
    while (std.mem.indexOfScalar(u8, rest, '[')) |open| {
        const close = std.mem.indexOfScalarPos(u8, rest, open, ']') orelse return error.InvalidButton;
        try buttons.append(gpa, try Button.parse(rest[open + 1 .. close]));
        rest = rest[close + 1 ..];
    }
    return buttons;
}

fn reachableSum(gpa: std.mem.Allocator, text: []const u8, presses: usize) !u64 {
    var buttons = try parseButtons(gpa, text);
    defer buttons.deinit(gpa);

    var seen: std.AutoHashMapUnmanaged(u64, void) = .empty;
    defer seen.deinit(gpa);
    var frontier: std.AutoHashMapUnmanaged(u64, void) = .empty;
    defer frontier.deinit(gpa);
    var next: std.AutoHashMapUnmanaged(u64, void) = .empty;
    defer next.deinit(gpa);

    try seen.put(gpa, 0, {});
    try frontier.put(gpa, 0, {});

    for (0..presses) |_| {
        next.clearRetainingCapacity();
        var it = frontier.keyIterator();
        while (it.next()) |value| {
            for (buttons.items) |b| {
                const v = try b.press(value.*);
                try next.put(gpa, v, {});
                try seen.put(gpa, v, {});
            }
        }
        std.mem.swap(std.AutoHashMapUnmanaged(u64, void), &frontier, &next);
    }

    var total: u64 = 0;
    var it = seen.keyIterator();
    while (it.next()) |v| total += v.*;
    return total;
}

const screen_max = 9999;

fn fourDigitSum(gpa: std.mem.Allocator, text: []const u8) !u64 {
    var buttons = try parseButtons(gpa, text);
    defer buttons.deinit(gpa);

    var seen: std.StaticBitSet(screen_max + 1) = .empty;
    var stack: std.ArrayList(u64) = .empty;
    defer stack.deinit(gpa);

    seen.set(0);
    try stack.append(gpa, 0);
    while (stack.pop()) |value| {
        for (buttons.items) |b| {
            const v = b.press(value) catch |err| switch (err) {
                error.Overflow, error.NoSpaceLeft => continue,
                else => return err,
            };
            if (v > screen_max or seen.isSet(v)) continue;
            seen.set(v);
            try stack.append(gpa, v);
        }
    }

    var total: u64 = 0;
    var it = seen.iterator(.{});
    while (it.next()) |v| total += v;
    return total;
}

test "button examples" {
    try std.testing.expectEqual(33, try (Button{ .append = "3" }).press(3));
    try std.testing.expectEqual(3, try (Button{ .append = "3" }).press(0));
    try std.testing.expectEqual(1353, try (Button{ .mul = 11 }).press(123));
    try std.testing.expectEqual(16, try (Button{ .div = 7 }).press(118));
    try std.testing.expectEqual(808, try (Button{ .replace = .{ .from = "1", .to = "8" } }).press(101));
    try std.testing.expectEqual(8, try (Button{ .replace = .{ .from = "0", .to = "8" } }).press(0));
    try std.testing.expectEqual(173, try (Button{ .oct = {} }).press(123));
    try std.testing.expectEqual(255, try (Button{ .oct = {} }).press(173));
    try std.testing.expectEqual(2, try (Button{ .bksp = {} }).press(26));
    try std.testing.expectEqual(0, try (Button{ .bksp = {} }).press(2));
    try std.testing.expectEqual(0, try (Button{ .bksp = {} }).press(0));
}

test "example microwave" {
    try std.testing.expectEqual(4268, try reachableSum(std.testing.allocator, "[9] [*9] [/2] [1->9] [oct] [bksp]\n", 3));
}

test "part 2 example" {
    try std.testing.expectEqual(35332647, try fourDigitSum(std.testing.allocator, "[9] [*9] [/2] [1->9] [oct] [bksp]\n"));
}
