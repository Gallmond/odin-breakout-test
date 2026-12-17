package main

import fmt "core:fmt"
import rl "vendor:raylib"

Game :: struct {
	display_size:   [2]i32,
	game_size:      [2]i32,
	background_col: rl.Color,
	paddle:         Paddle,
	ball:           Ball,
	bricks:         [dynamic]Brick,
	lives: i32,
	interface: Interface
}

main :: proc() {
	fmt.printfln("Hello World")

	g := Game {
		display_size   = {800, 500},
		game_size      = {800, 500},
		background_col = rl.BROWN,
		lives = 2
	}
	g.paddle = init_paddle(g)
	g.ball = init_ball()
	g.bricks = init_brick_grid(g)
	g.interface = init_interface(g)

	//TODO We do not get aspect ratio resizing for free. Come back to this.
	// rl.SetConfigFlags({rl.ConfigFlag.WINDOW_RESIZABLE}) // a 'bitset literal'

	rl.InitWindow(g.display_size[0], g.display_size[1], "Breakout Test")
	rl.SetTargetFPS(60)
	defer rl.CloseWindow()

	for !rl.WindowShouldClose() {
		dt := rl.GetFrameTime()

		rl.BeginDrawing()
		rl.ClearBackground(g.background_col)

		// === UPDATES ===
		if g.lives >= 0 {
			update_paddle(&g, dt)
			update_ball(&g, &g.ball, dt)
			update_bricks(&g)
		}
		update_interface(&g)

		// === DRAWS ===
		draw_paddle(g.paddle, dt)
		draw_ball(g.ball)
		draw_bricks(g)
		draw_interface(g)

		rl.EndDrawing()
	}

}
