package main

import "core:fmt"
import sdl "vendor:sdl3"

WINDOW_WIDTH :: BOARD_SIZE_IN_PIXELS
WINDOW_HEIGHT :: BOARD_SIZE_IN_PIXELS
BOARD_SIZE_IN_PIXELS :: 800
BOARD_GRID_WIDTH :: 4
CELL_PADDING :: 20

Board_Set :: bit_set[0..=24;u32]

Board :: struct {
	x,o : Board_Set
}

LANES := [?]Board_Set{
	{0, 1, 2, 3},
	{1, 2, 3, 4},
	{5, 6, 7, 8},
	{6, 7, 8, 9},
	{10, 11, 12, 13},
	{11, 12, 13, 14},
	{15, 16, 17, 18},
	{16, 17, 18, 19},
	{20, 21, 22, 23},
	{21, 22, 23, 24},
	{0, 5, 10, 15},
	{1, 6, 11, 16},
	{2, 7, 12, 17},
	{3, 8, 13, 18},
	{4, 9, 14, 19},
	{5, 10, 15, 20},
	{6, 11, 16, 21},
	{7, 12, 17, 22},
	{8, 13, 18, 23},
	{9, 14, 19, 24},
	{0, 6, 12, 18},
	{1, 7, 13, 19},
	{5, 11, 17, 23},
	{6, 12, 18, 24},
	{15, 11, 7, 3},
	{16, 12, 8, 4},
	{20, 16, 12, 8},
	{21, 17, 13, 9},
}

main :: proc() {

	if !sdl.Init({.VIDEO}) {
		panic("cannot init SDL3")
	}
	defer sdl.Quit()

	window := sdl.CreateWindow("5x5 tic tac toe", WINDOW_WIDTH, WINDOW_HEIGHT, {})
	if window == nil {
		panic("cannot create window")
	}
	defer sdl.DestroyWindow(window)

	renderer := sdl.CreateRenderer(window, nil)
	if renderer == nil {
		panic("cannot create renderer")
	}
	defer sdl.DestroyRenderer(renderer)

	texture_x := load_texture_from_file(renderer, "./assets/x.png")
	texture_o := load_texture_from_file(renderer, "./assets/o.png")

	board := Board{
		x = {},
		o = {}
	}

	running := true
	clicked_cell := -1
	hover_cell := -1
	current_player_x := true
	game_ended := false
	victory_lane := -1



	for running {

		// event handling:
		event : sdl.Event
		for sdl.PollEvent(&event) {
			#partial switch event.type {
				case sdl.EventType.QUIT: running = false
				case sdl.EventType.KEY_DOWN : {
					if event.key.scancode == sdl.Scancode.ESCAPE {
						running = false
					}
				}
				case sdl.EventType.MOUSE_BUTTON_DOWN : {
					clicked_cell = mouse_coord_to_cell(event.button.x, event.button.y)
				}
				case sdl.EventType.MOUSE_MOTION : {
					hover_cell = mouse_coord_to_cell(event.motion.x, event.motion.y)
				}
			}
				

		}

		// update:

		if !game_ended && clicked_cell != -1 && (clicked_cell not_in (board.x + board.o)) {
			current_player_board := &board.x if current_player_x else &board.o    
			current_player_board^ = current_player_board^ + {clicked_cell}
			won, won_on_lane := check_for_victory(current_player_board^)
			if won {
				game_ended = true
				victory_lane = won_on_lane
				fmt.println("game ended in a victory for ", "X" if current_player_x else "O")
			}
			if check_for_draw(board.x, board.o) {
				game_ended = true
				fmt.print("game ended in a draw")
			}
			clicked_cell = -1
			current_player_x = !current_player_x
		}

		// redner:
		sdl.SetRenderDrawColor(renderer, 0xDE, 0xDE, 0xDE, 0xFF)
		sdl.RenderClear(renderer)

		draw_board_grid(renderer)


		current_player_texture := texture_x if current_player_x else texture_o
		current_player_color := X_COLOR if current_player_x else O_COLOR

		for i in 0..=24  {
			alpha : u8 = 0xFF
			if game_ended {
				if victory_lane == -1 {
					// draw
					alpha = 0x55
				} else {
					if i not_in LANES[victory_lane] {
						alpha = 0x55
					}
				}

			}
			if i in board.x {
				draw_board_mark(i, renderer, texture_x, X_COLOR, alpha)
			}
			if i in board.o {
				draw_board_mark(i, renderer, texture_o, O_COLOR, alpha)
			}
		}

		if !game_ended && hover_cell != -1 && (hover_cell not_in (board.x + board.o)) {
			draw_board_mark(hover_cell, renderer, current_player_texture , current_player_color, 0x7F)
		}


		sdl.RenderPresent(renderer)

	}




}

Color :: [3]u8

X_COLOR :: Color{0x10, 0x40, 0x70}
O_COLOR :: Color{0xBB, 0x77, 0x10}

draw_board_mark :: proc(cell : int, renderer: ^sdl.Renderer, texture: ^sdl.Texture, color: Color, alpha : u8) {

	sdl.SetTextureColorMod(texture, color[0], color[1], color[2])
	sdl.SetTextureAlphaMod(texture, alpha)
	rect := sdl.FRect{
		w = BOARD_SIZE_IN_PIXELS/5  - 2*CELL_PADDING,
		h = BOARD_SIZE_IN_PIXELS/5  - 2*CELL_PADDING,
		x = f32 ( (cell%5) * (BOARD_SIZE_IN_PIXELS/5)+ CELL_PADDING),
		y = f32 ( (cell/5) * (BOARD_SIZE_IN_PIXELS/5) + CELL_PADDING)
	}
	sdl.RenderTexture(renderer, texture, nil, &rect)
}

load_texture_from_file :: proc(renderer: ^sdl.Renderer, filename : cstring) -> ^sdl.Texture {
	surface := sdl.LoadPNG(filename)
	if surface == nil {
		panic(fmt.tprintf("cannot load file %s", filename))
	}
	defer sdl.DestroySurface(surface)
	texture := sdl.CreateTextureFromSurface(renderer, surface)
	if texture == nil {
		panic(fmt.tprintf("cannot create texture from surface for file &s", filename))
	}
	return texture
}

draw_board_grid :: proc(renderer : ^sdl.Renderer) {
	sdl.SetRenderDrawColor(renderer, 0x44, 0x44, 0x44, 0xFF)
	for i:= 1; i<5; i+=1 {
		rect := sdl.FRect{
			x = f32 ((i*BOARD_SIZE_IN_PIXELS/5) - (BOARD_GRID_WIDTH/2)),
			y = 0,
			w = f32(BOARD_GRID_WIDTH),
			h = BOARD_SIZE_IN_PIXELS
		}
		sdl.RenderFillRect(renderer, &rect)

		rect = sdl.FRect{
			y = f32 ((i*BOARD_SIZE_IN_PIXELS/5) - (BOARD_GRID_WIDTH/2)),
			x = 0,
			h = f32(BOARD_GRID_WIDTH),
			w = BOARD_SIZE_IN_PIXELS
		}
		sdl.RenderFillRect(renderer, &rect)
	}
} 

mouse_coord_to_cell :: proc(x, y : f32) -> int {
	row := 5 * y / BOARD_SIZE_IN_PIXELS
	col := 5 * x / BOARD_SIZE_IN_PIXELS

	if row >= 0 && row < 5 && col >= 0 && col < 5 {
		return int(row)*5 + int(col)
	}
	return -1;
}

check_for_victory :: proc(b : Board_Set) -> (bool, int) {
	for lane, index in LANES {
		if b >= lane {
			return true, index
		}
	}
	return false, -1
}

check_for_draw :: proc(b1, b2 : Board_Set) -> bool {
	return card(b1+b2)==25
}



