package main

import fmt "core:fmt"
import strings "core:strings"
import rl "vendor:raylib"

Interface :: struct {
    lives: string
}

init_interface :: proc(g: Game) -> Interface {
    return Interface {
        lives = fmt.tprintf("%i lives", g.lives)
    }
}

update_interface :: proc(g: ^Game) {
    g.interface.lives = fmt.tprintf("%i lives", max(g.lives, 0))
}

draw_interface :: proc(g: Game) {
    c: cstring = strings.clone_to_cstring(g.interface.lives)
    font_size :i32= 30
    y: i32 = g.game_size.y - 10 - font_size
    rl.DrawText(c, 10, y, font_size, rl.BLACK)

    if g.lives < 0 {
        rl.DrawRectangle(0,0,g.display_size.x, g.display_size.y, {0,0,0,255/2})

        gameover :cstring = "Game Over"
        gameover_font_size:i32 = 50
        m := rl.MeasureText(gameover, gameover_font_size)
        
        x := (f32(g.game_size.x) * 0.5) - (f32(m) * 0.5)
        y := f32(g.game_size.y) * 0.5 - 25
        rl.DrawText(gameover, i32(x), i32(y), gameover_font_size, rl.RED)
    }
}