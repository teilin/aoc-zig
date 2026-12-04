const std = @import("std");

pub fn solve(gpa: std.mem.Allocator) !void {
    const input = @embedFile("./data/day03.txt");

    std.debug.print("Part 1 (aligned squares): {d}\n", .{try countSquares(gpa, input, .aligned)});
    std.debug.print("Part 2 (any rotation):    {d}\n", .{try countSquares(gpa, input, .rotated)});
}

const Mode = enum { aligned, rotated };

fn countSquares(gpa: std.mem.Allocator, map: []const u8, comptime mode: Mode) !u64 {
    var rows: std.ArrayList([]const u8) = .empty;
    defer rows.deinit(gpa);

    var it = std.mem.splitScalar(u8, map, '\n');
    while (it.next()) |line| {
        const row = std.mem.trimEnd(u8, line, "\r");
        if (row.len > 0) try rows.append(gpa, row);
    }
    const grid = Grid{ .rows = rows.items };

    const size: i64 = @intCast(@max(grid.rows.len, grid.width()));
    var count: u64 = 0;
    for (grid.rows, 0..) |row, ry| {
        for (row, 0..) |ch, rx| {
            if (ch != '#') continue;
            const x: i64 = @intCast(rx);
            const y: i64 = @intCast(ry);
            var a: i64 = 1;
            while (a < size) : (a += 1) {
                const max_b: i64 = if (mode == .aligned) 0 else size - a - 1;
                var b: i64 = 0;
                while (b <= max_b) : (b += 1) {
                    if (grid.tree(x + a, y + b) and
                        grid.tree(x + a - b, y + b + a) and
                        grid.tree(x - b, y + a))
                        count += 1;
                }
            }
        }
    }
    return count;
}

const Grid = struct {
    rows: []const []const u8,

    fn width(g: Grid) usize {
        var w: usize = 0;
        for (g.rows) |r| w = @max(w, r.len);
        return w;
    }

    fn tree(g: Grid, x: i64, y: i64) bool {
        if (x < 0 or y < 0) return false;
        const ux: usize = @intCast(x);
        const uy: usize = @intCast(y);
        return uy < g.rows.len and ux < g.rows[uy].len and g.rows[uy][ux] == '#';
    }
};

fn expectSquares(expected: u64, map: []const u8) !void {
    try std.testing.expectEqual(expected, try countSquares(std.testing.allocator, map, .aligned));
}

fn expectRotated(expected: u64, map: []const u8) !void {
    try std.testing.expectEqual(expected, try countSquares(std.testing.allocator, map, .rotated));
}

test "one square each" {
    try expectSquares(1,
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    );
    try expectSquares(1,
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    );
    try expectSquares(1,
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    );
    try expectSquares(1,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    );
}

test "two squares each" {
    try expectSquares(2,
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    );
    try expectSquares(2,
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    );
    try expectSquares(2,
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    );
    try expectSquares(2,
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    );
}

test "five and thirty" {
    try expectSquares(5,
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    );
    try expectSquares(30,
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    );
}

test "part 2: one square each" {
    try expectRotated(1,
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    );
    try expectRotated(1,
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    );
    try expectRotated(1,
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    );
    try expectRotated(1,
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    );
}

test "part 2: six squares each" {
    try expectRotated(6,
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    );
    try expectRotated(6,
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    );
}

test "part 2: five and 196" {
    try expectRotated(5,
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    );
    try expectRotated(196,
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    );
}
