package main

import "core:math/linalg"
import rl "vendor:raylib"

BRICK_W :: 75
BRICK_H :: 30

COLORS: [4]rl.Color = {rl.GREEN, rl.BLUE, rl.RED, rl.YELLOW}

Brick :: struct {
	pos:       rl.Vector2,
	size:      [2]i32,
	col:       rl.Color,
	destroyed: bool,
}

init_brick_grid :: proc(g: Game) -> [dynamic]Brick {
	side_margin_px: i32 = 10
	brick_gap: i32 = 5
	brick_rows: i32 = 3
	bricks: [dynamic]Brick

	// how many bricks can we fit in widthways
	// TODO this can definitely be cleaned up
	available_space_x := g.game_size.x - side_margin_px * 2
	max_brick_count: i32 = 0
	total_used_volume: i32 = 0
	for true {
		new_total_volume := total_used_volume
		max_brick_count += 1
		total_gap_size := (brick_gap * (max_brick_count - 1))
		total_brick_size := BRICK_W * (max_brick_count)
		new_total_volume = total_gap_size + total_brick_size

		if new_total_volume > i32(available_space_x) {
			max_brick_count -= 1 // yikes m8
			break
		}

		total_used_volume = new_total_volume
	}

	left_offset := f32(available_space_x - total_used_volume) * 0.5

	for y: i32 = 0; y < brick_rows; y += 1 {
		for i: i32 = 0; i < i32(max_brick_count); i += 1 {
			col := COLORS[y % len(COLORS)]
			append(
				&bricks,
				init_brick(
					rl.Vector2 {
						left_offset + f32(side_margin_px) + f32((BRICK_W + brick_gap) * i),
						f32(side_margin_px) + f32((BRICK_H + brick_gap) * y),
					},
					col,
				),
			)
		}
	}

	return bricks
}

init_brick :: proc(at: rl.Vector2, col: rl.Color) -> Brick {
	return Brick{pos = at, size = {BRICK_W, BRICK_H}, col = col, destroyed = false}
}

update_bricks :: proc(g: ^Game) {
	for &b in g.bricks {
		if b.destroyed do continue

		b_rect := rl.Rectangle{b.pos.x, b.pos.y, f32(b.size.x), f32(b.size.y)}

		if rectangle_contains(g.ball.pos, b_rect) {
			b.destroyed = true
			if vec, ok := get_reflected_vector(b_rect, {g.ball.prev_pos, g.ball.pos}).?; ok {
				g.ball.vel = linalg.normalize(vec) * linalg.length(g.ball.vel)
			}
		}
	}
}

draw_bricks :: proc(g: Game) {
	for b in g.bricks {
		if b.destroyed do continue
		rl.DrawRectanglePro(
			rl.Rectangle{b.pos.x, b.pos.y, f32(b.size.x), f32(b.size.y)},
			{0, 0},
			0,
			b.col,
		)
	}
}
