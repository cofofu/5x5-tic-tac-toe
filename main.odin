package main

import "core:fmt"
import sdl "vendor:sdl3"

WINDOW_WIDTH :: BOARD_SIZE_IN_PIXELS
WINDOW_HEIGHT :: BOARD_SIZE_IN_PIXELS
BOARD_SIZE_IN_PIXELS :: 800
BOARD_GRID_WIDTH :: 4
CELL_PADDING :: 20

Board_set :: bit_set[0..=24;u32]

Board :: struct {
	x,o : Board_set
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

		if clicked_cell != -1 && (clicked_cell not_in (board.x + board.o)) {
			current_player_board := &board.x if current_player_x else &board.o    
			current_player_board^ = current_player_board^ + {clicked_cell}
			clicked_cell = -1
			current_player_x = !current_player_x
		}

		// redner:
		sdl.SetRenderDrawColor(renderer, 0xDE, 0xDE, 0xDE, 0xFF)
		sdl.RenderClear(renderer)

		draw_board_grid(renderer)

		for i in 0..=24  {
			if i in board.x {
				draw_board_mark(i, renderer, texture_x, X_COLOR, 0xFF)
			}
			if i in board.o {
				draw_board_mark(i, renderer, texture_o, O_COLOR, 0xFF)
			}
		}

		if hover_cell != -1 && (hover_cell not_in (board.x + board.o)) {
			draw_board_mark(hover_cell, renderer, texture_x if current_player_x else texture_o , X_COLOR if current_player_x else O_COLOR, 0x7F)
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

	if row >= 0 && row <= 5 && col >= 0 && col <= 5 {
		return int(row)*5 + int(col)
	}
	return -1;
}