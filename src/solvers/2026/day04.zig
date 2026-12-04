const std = @import("std");

pub fn solve(gpa: std.mem.Allocator) !void {
    const input = @embedFile("./data/day04.txt");

    std.debug.print("Part 1 (instructions): {d}\n", .{totalInstructions(input)});
    std.debug.print("Part 2 (one barcode):  {d}\n", .{try joinedInstructions(gpa, input)});
}

fn joinedInstructions(gpa: std.mem.Allocator, document: []const u8) !usize {
    var code: std.ArrayList(u8) = .empty;
    defer code.deinit(gpa);
    for (document) |ch| {
        if (!std.ascii.isWhitespace(ch)) try code.append(gpa, ch);
    }
    return shortestProgram(code.items);
}

fn totalInstructions(list: []const u8) u64 {
    var total: u64 = 0;
    var it = std.mem.splitScalar(u8, list, '\n');
    while (it.next()) |line| {
        const code = std.mem.trimEnd(u8, line, "\r");
        if (code.len > 0) total += shortestProgram(code);
    }
    return total;
}

fn shortestProgram(code: []const u8) usize {
    var p: usize = 1;
    while (p < code.len) : (p += 1) {
        if (fitsPeriod(code, p)) return p;
    }
    return code.len;
}

fn fitsPeriod(code: []const u8, p: usize) bool {
    for (0..p) |start| {
        var color: u8 = '?';
        var i = start;
        while (i < code.len) : (i += p) {
            const ch = code[i];
            if (ch == '?') continue;
            if (color == '?') {
                color = ch;
            } else if (color != ch) return false;
        }
    }
    return true;
}

test "example barcodes" {
    try std.testing.expectEqual(3, shortestProgram("rgbrgbrgbr"));
    try std.testing.expectEqual(2, shortestProgram("?rv"));
    try std.testing.expectEqual(5, shortestProgram("o??v???y"));
    try std.testing.expectEqual(4, shortestProgram("??bg?v??"));
    try std.testing.expectEqual(1, shortestProgram("??b?????"));
    try std.testing.expectEqual(1, shortestProgram("???"));
}

test "example total" {
    try std.testing.expectEqual(16, totalInstructions(
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
        \\
    ));
}

test "part 2 example" {
    try std.testing.expectEqual(16, try joinedInstructions(std.testing.allocator,
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
        \\
    ));
}
