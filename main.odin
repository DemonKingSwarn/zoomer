package zoomer

import "core:fmt"
import "core:os"
import "core:strings"

import rl "vendor:raylib"
import rlgl "vendor:raylib/rlgl"

ss_path : string

RADIUS :: 120.0

camera : rl.Camera2D

main :: proc() {

    camera.zoom = 1.0

    home, found := os.lookup_env("HOME", context.allocator)
    ss_path = fmt.tprintf("%s/.cache/zoomer.png", home)

    ss_cmd := []string{"grim", ss_path}

    desc := os.Process_Desc{
        command = ss_cmd,
        stdout = os.stdout,
        stderr = os.stderr,
    }

    state, err := os.process_start(desc)

    waited_state, wait_err := os.process_wait(state)

    img := rl.LoadImage(strings.clone_to_cstring(ss_path, context.temp_allocator))

    WINDOW_WIDTH := img.width
    WINDOW_HEIGHT := img.height

    rl.InitWindow(WINDOW_WIDTH, WINDOW_HEIGHT, "zoomer!")
    rl.SetTargetFPS(60)

    tex := rl.LoadTextureFromImage(img)

    mask_texture := rl.LoadRenderTexture(WINDOW_WIDTH, WINDOW_HEIGHT)
    rl.UnloadImage(img)

    for !rl.WindowShouldClose() {
        mouse_pos := rl.GetMousePosition()
        wheel := rl.GetMouseWheelMove()

        if wheel != 0 {
            mouse_world_pos := rl.GetScreenToWorld2D(mouse_pos, camera)

            camera.offset = mouse_pos
            camera.target = mouse_world_pos

            scale_factor := 1.0 + (0.1 * wheel)
            camera.zoom *= scale_factor
            if camera.zoom < 0.1 {
                camera.zoom = 0.1
            }
        }

        rl.BeginTextureMode(mask_texture)
            rl.ClearBackground(rl.Color{0, 0, 0, 230})

            rl.BeginBlendMode(rl.BlendMode.SUBTRACT_COLORS)

                rl.DrawCircleV(mouse_pos, RADIUS, rl.Color{0, 0, 0, 255})
            rl.EndBlendMode()
        rl.EndTextureMode()

        rl.BeginDrawing()
            rl.ClearBackground(rl.DARKGRAY)

            rl.BeginMode2D(camera)
                rl.DrawTexture(tex, 0, 0, rl.WHITE)

                source_rec := rl.Rectangle{0, 0, f32(mask_texture.texture.width), -f32(mask_texture.texture.height)}
                dest_rec   := rl.Rectangle{0, 0, f32(WINDOW_WIDTH), f32(WINDOW_HEIGHT)}

                rl.DrawTexturePro(mask_texture.texture, source_rec, dest_rec, rl.Vector2{0, 0}, 0.0, rl.WHITE)
            rl.EndMode2D()
        rl.EndDrawing()
    }

    rl.UnloadTexture(tex)
    rl.UnloadRenderTexture(mask_texture)
    rl.CloseWindow()
}
