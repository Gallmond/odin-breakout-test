package main

import rand "core:math/rand"
import rl "vendor:raylib"

// when impacting the paddle, how strong is the velocity redirect
// just adjust until it feels good
BOUNCE_REDIRECT_STRENGTH :: 10

Ball :: struct {
	vel:      rl.Vector2,
	pos:      rl.Vector2,
	prev_pos: rl.Vector2,
	col:      rl.Color,
	rad:      i32,
	launched: bool,
}

init_ball :: proc() -> Ball {
	return Ball {
		vel      = rl.Vector2 {
			rand.float32_range(-333, 333),
			-250, // -y is up
		},
		pos      = {100, 100},
		col      = rl.GREEN,
		rad      = 5, // radius pixels,
		launched = false,
	}
}

// ball is drawn from centre, so we can calculate collision from pos w/o offsets
update_ball :: proc(g: ^Game, b: ^Ball, dt: f32) {
	b.prev_pos = b.pos

	if rl.IsKeyPressed(.SPACE) do b.launched = true

	// move with paddle if not yet launched
	if !b.launched {
		b.pos.x = g.paddle.pos.x + f32(g.paddle.size.x) * 0.5
		b.pos.y = g.paddle.pos.y - f32(b.rad)
		return
	}

	// move with velocity
	new_pos := b.pos + b.vel * dt

	// check game boundary collision, reflecting exactly
	if new_pos.y > f32(g.game_size.y) { // death on floor collision
		b.launched = false
		g.lives -= 1
		return
	}

	if new_pos.y < 0 {
		b.vel.y *= -1
		return
	}
	if new_pos.x < 0 || new_pos.x > f32(g.game_size.x) {
		b.vel.x *= -1
		return
	}

	new_angle, reflected := paddle_reflect(g.paddle, b^, new_pos).?
	if reflected {
		b.vel = new_angle
		return
	}

	b.pos = new_pos
}

paddle_reflect :: proc(p: Paddle, b: Ball, ball_new_pos: rl.Vector2) -> Maybe(rl.Vector2) {
	// check paddle collision, reflecting exactly
	paddle_rect := rl.Rectangle{p.pos.x, p.pos.y, f32(p.size.x), f32(p.size.y)}

	if !rectangle_contains(ball_new_pos, paddle_rect) do return nil

	paddle_centre_x := paddle_rect.x + paddle_rect.width * 0.5
	ball_dist := ball_new_pos.x - paddle_centre_x
	return rl.Vector2{ball_dist * f32(BOUNCE_REDIRECT_STRENGTH), b.vel.y * -1}
}

draw_ball :: proc(b: Ball) {
	rl.DrawCircle(i32(b.pos.x), i32(b.pos.y), f32(b.rad), b.col)
}
