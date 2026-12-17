package main

import rl "vendor:raylib"

PADDLE_SPEED :: 500 // units per second
PADDLE_W :: 100
PADDLE_H :: 20
PADDLE_COL :: rl.WHITE
PADDLE_BOTTOM_OFFSET :: 40 // pixels from the bottom of the screen

Paddle :: struct {
	col:   rl.Color,
	pos:   rl.Vector2,
	size:  [2]i32,
	speed: f32,
}

init_paddle :: proc(g: Game) -> Paddle {
	return Paddle {
		col = PADDLE_COL,
		pos = rl.Vector2 {
			f32(g.game_size[0]) * 0.5,
			f32(g.game_size[1]) - PADDLE_BOTTOM_OFFSET - PADDLE_H,
		},
		size = {PADDLE_W, PADDLE_H},
		speed = PADDLE_SPEED,
	}
}

draw_paddle :: proc(p: Paddle, dt: f32) {
	rl.DrawRectanglePro(
		rl.Rectangle{p.pos[0], p.pos[1], f32(p.size[0]), f32(p.size[1])},
		{0, 0},
		0,
		p.col,
	)
}

update_paddle :: proc(g: ^Game, dt: f32) {
	p := &g.paddle
	frame_speed := p.speed * dt

	new_x := p.pos.x

	if rl.IsKeyDown(.RIGHT) do new_x = p.pos.x + frame_speed
	if rl.IsKeyDown(.LEFT) do new_x = p.pos.x - frame_speed

	// Check if new pos would put paddle outside screen, and snap it back if so
	if new_x < 0 {
		new_x = 0
	}
	if new_x + f32(p.size.x) > f32(g.game_size.x) {
		new_x = f32(g.game_size.x - p.size.x)
	}

	p.pos.x = new_x
}
