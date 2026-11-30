/*************************************************
 *File----------src/main.c
 *Project-------Compute-Shaders
 *Author--------Justin Kachele
 *Created-------Wednesday Nov 11, 2026 12:38:04 EST
 *License-------GNU GPL-3.0
 ************************************************/

#include <stdio.h>
#include "util.h"
#include "gfx/window.h"
#include "gfx/render.h"
#include "items/slime.h"
#include "imgui/imguiAPI.h"

float WindowWidth  = 1280.0f;
float WindowHeight = 720.0f;

float ViewWidth;
float ViewHeight;

void imguiRender(struct renderer *renderer) {
                struct slimeData *slime = renderer->items[0].data;
                struct slimeSettings *settings = &slime->settings;

                imgui_newFrame();
                // imgui_showDemoWindow();
                imgui_startRender();
                imgui_text("FPS: %.1f", renderer->avgFps);

                imgui_seperatorText("Slime");
                imgui_pushItemWidth(-100);
                imgui_checkbox("Update Enable", &renderer->items[0].updateEnable);
                imgui_dragFloat("Diffuse", &slime->diffuseRate, 0.01, 0, 20, "%.2f");
                imgui_dragFloat("Decay", &slime->decayRate, 0.001, 0, 0.5, "%.3f");
                imgui_seperatorText("Slime Settings");
                imgui_dragFloat("Move Speed", &settings->moveSpeed, 0.1, 0, 1000, "%.1f");
                imgui_dragFloat("Turn Speed", &settings->turnSpeed, 0.1, 0, 1000, "%.1f");
                imgui_dragFloat("Sensor Angle", &settings->sensorAngle, 0.1, 0, 120, "%.1f");
                imgui_dragFloat("Sensor Offset", &settings->sensorOffset, 0.1, 0, 100, "%.1f");
                imgui_dragInt("Sensor Size", &settings->sensorSize, 0.1, 1, 3, "%d");
                imgui_popItemWidth();

                imgui_finishRender();
}

int main(int argc, char *argv[]) {
        GLFWwindow *window = win_init("Hello Window", WindowWidth, WindowHeight);
        ViewWidth = WindowWidth;
        ViewHeight = WindowHeight;

        struct renderer renderer = render_init(WindowWidth, WindowHeight);

        imgui_init(window);

        float deltaTime = 0.0f; // Time between current and last frame
        float lastFrame = 0.0f; // Time of last frame

        // Main Rendering Loop
        while (!glfwWindowShouldClose(window)) {
                // Get frame time
                float currentFrame = glfwGetTime();
                deltaTime = currentFrame - lastFrame;
                lastFrame = currentFrame;

                // User Inputs
                win_processInput(window, deltaTime, &renderer.camera);

                // Update
                cam_update(&renderer.camera, ViewWidth, ViewHeight, WindowWidth, WindowHeight);
                render_update(&renderer, deltaTime);

                // Rendering
                render(renderer);

                // Render ImGui on top
                imguiRender(&renderer);

                // Display the buffer to the window and check/call events
                glfwSwapBuffers(window);
                glfwPollEvents();
        }

        // Exit
        imgui_shutdown();
        glfwTerminate();
        return 0;
}

