const std = @import("std");

const Day01 = @import("./solvers/2026/day01.zig");
const Day02 = @import("./solvers/2026/day02.zig");
const Day03 = @import("./solvers/2026/day03.zig");
const Day04 = @import("./solvers/2026/day04.zig");
const Day05 = @import("./solvers/2026/day05.zig");

pub const Puzle2026 = struct {
    allocator: std.mem.Allocator,

    pub fn run(allocator: std.mem.Allocator, day: u64) !void {
        switch (day) {
            1 => {
                try Day01.solve(allocator);
            },
            2 => {
                try Day02.solve(allocator);
            },
            3 => {
                try Day03.solve(allocator);
            },
            4 => {
                try Day04.solve(allocator);
            },
            5 => {
                try Day05.solve(allocator);
            },
            else => {
                std.debug.print("No puzzel solver for day: {d}", .{day});
            },
        }
    }
};
