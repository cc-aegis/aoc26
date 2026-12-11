const std = @import("std");

const Task = struct {
    initial_config: []const u8,
    password_start: usize,
    password_length: usize,

    fn deinit(self: *Task, allocator: std.mem.Allocator) void {
        allocator.free(self.initial_config);
    }
};

fn load_task(io: std.Io, allocator: std.mem.Allocator) !Task {
    const content = try std.Io.Dir.cwd().readFileAlloc(io, "data.txt", allocator, .unlimited);
    defer allocator.free(content);

    var lines = std.mem.splitScalar(u8, content, '\n');

    const first = std.mem.trimEnd(u8, lines.next() orelse return error.InputFormatError, "\r");
    if (!std.mem.startsWith(u8, first, "Seed: ")) return error.InputFormatError;
    const initial_config = try allocator.dupe(u8, first["Seed: ".len..]);

    const second = std.mem.trimEnd(u8, lines.next() orelse return error.InputFormatError, "\r");
    if (!std.mem.startsWith(u8, second, "Password start: ")) return error.InputFormatError;
    const password_start = try std.fmt.parseInt(usize, second["Password start: ".len..], 10);

    const third = std.mem.trimEnd(u8, lines.next() orelse return error.InputFormatError, "\r");
    if (!std.mem.startsWith(u8, third, "Password length: ")) return error.InputFormatError;
    const password_length = try std.fmt.parseInt(usize, third["Password length: ".len..], 10);

    return Task{
        .initial_config = initial_config,
        .password_start = password_start,
        .password_length = password_length,
    };
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    var gpa = std.heap.DebugAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var task = try load_task(io, allocator);
    defer task.deinit(allocator);

    const solution_a = try solve_task_a(allocator, &task);
    defer allocator.free(solution_a);

    std.debug.print("{s}\n", .{solution_a});

    const solution_b = try solve_task_b(allocator, &task);
    defer allocator.free(solution_b);

    std.debug.print("{s}\n", .{solution_b});
}

fn revmemcpy(dst: []u8, src: []u8) void {
    std.debug.assert(dst.len == src.len);

    for (0..src.len) |idx| {
        dst[src.len - idx - 1] = src[idx];
    }
}

fn solve_task_a(allocator: std.mem.Allocator, task: *const Task) ![]u8 {
    const array = try allocator.alloc(u8, (task.password_start + task.password_length) << 1);
    defer allocator.free(array);

    var end = task.initial_config.len;
    @memcpy(array[0..end], task.initial_config);
    var idx: usize = 0;
    while (end < task.password_start + task.password_length) : (idx += 1) {
        revmemcpy(array[end .. end + idx + 1], array[idx .. (idx << 1) + 1]); // TODO: reverse memcpy
        end += idx + 1;
    }

    return allocator.dupe(u8, array[task.password_start - 1 .. task.password_start + task.password_length - 1]);
}

fn solve_task_b(allocator: std.mem.Allocator, task: *const Task) ![]u8 {
    const array = try allocator.alloc(u8, task.password_length);

    for (0..task.password_length) |idx| {
        array[idx] = get_at(task.initial_config, task.password_start + idx + 100000000000000 - 1);
    }

    return array;
}

fn get_at(initial_config: []const u8, idx: u64) u8 {
    if (idx < initial_config.len) {
        return initial_config[idx];
    }

    const zone_idx = reverse_gauss(idx - initial_config.len);
    const zone_offset = idx - initial_config.len - gauss(zone_idx);

    return get_at(initial_config, 2 * zone_idx - zone_offset);
}

// 0 -> 0
// 1 -> 1
// 2 -> 3
// 3 -> 6
fn gauss(x: u64) u64 {
    return x * (x + 1) / 2;
}

// 0 -> 0
// 1..=2 -> 1
// 3..=5 -> 2
// 6..=10 -> 3
fn reverse_gauss(x: u64) u64 {
    return (std.math.sqrt(8 * x + 1) - 1) >> 1;
}

// y = x * (x + 1) / 2
// 0 = x ^ 2 + x - 2 * y
// x = -0.5 + sqrt(0.25 + 2 * y)
