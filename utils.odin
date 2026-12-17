package main

import rl "vendor:raylib"

rectangle_contains :: proc(point: [2]f32, rect: rl.Rectangle) -> bool {
	outside_x := point.x < rect.x || point.x > rect.x + rect.width
	outside_y := point.y < rect.y || point.y > rect.y + rect.height

	return !outside_x && !outside_y
}

// (start_x, start_y, end_x, end_y)
get_line_components :: proc(line: [2]rl.Vector2) -> (f32, f32, f32, f32) {
	return line[0].x, line[0].y, line[1].x, line[1].y
}

// @see: https://www.101computing.net/bouncing-algorithm-in-a-platform-game/
get_reflected_vector :: proc(r: rl.Rectangle, line: [2]rl.Vector2) -> Maybe(rl.Vector2) {
	line_start_x, line_start_y, line_end_x, line_end_y := get_line_components(line)

	// movement vector
	dx := line_end_x - line_start_x
	dy := line_end_y - line_start_y

	// entry and exit
	tx1 := (r.x - line_start_x) / dx
	tx2 := (r.x + r.width - line_start_x) / dx
	t_entry_x := min(tx1, tx2)
	t_exit_x := max(tx1, tx2)

	ty1 := (r.y - line_start_y) / dy
	ty2 := (r.y + r.height - line_start_y) / dy
	t_entry_y := min(ty1, ty2)
	t_exit_y := max(ty1, ty2)

	t_entry := max(t_entry_x, t_entry_y)
	t_exit := max(t_exit_x, t_exit_y)

	// is there an actual collision?
	if t_entry > t_exit || t_entry < 0 || t_entry > 1 {
		return nil
	}

	// otherwise reflect
	if t_entry_x > t_entry_y {
		return rl.Vector2{-dx, dy}
	}

	return rl.Vector2{dx, -dy}
}
