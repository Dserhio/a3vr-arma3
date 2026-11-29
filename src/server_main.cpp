#include "openxr_tracker.hpp"
#include "shared_state.hpp"
#include "game_context.hpp"

#include <chrono>
#include <cstdlib>
#include <cwchar>
#include <filesystem>
#include <string>
#include <string_view>
#include <thread>
#include <windows.h>

namespace {


} // namespace

int main(int argc, char** argv) {
    HANDLE instance_mutex = CreateMutexA(nullptr, TRUE, "Local\\A3VR_Server_Instance_v31");
    if (instance_mutex == nullptr || GetLastError() == ERROR_ALREADY_EXISTS) return 0;

    DWORD parent_pid = 0;
    for (int index = 1; index + 1 < argc; ++index) {
        if (std::string_view(argv[index]) == "--parent") {
            parent_pid = static_cast<DWORD>(std::strtoul(argv[index + 1], nullptr, 10));
        }
    }
    HANDLE parent = parent_pid != 0 ? OpenProcess(SYNCHRONIZE, FALSE, parent_pid) : nullptr;
    const auto start_parent_watchdog = [](HANDLE watched_parent) {
        // This watcher must never call OpenXR or wait for the tracker thread.
        // TerminateProcess avoids loader-lock/runtime shutdown deadlocks when a
        // vendor OpenXR call remains blocked after Arma has already exited.
        std::thread([watched_parent] {
            WaitForSingleObject(watched_parent, INFINITE);
            TerminateProcess(GetCurrentProcess(), 0);
        }).detach();
    };
    if (parent != nullptr) start_parent_watchdog(parent);

    a3vr::SharedState shared;
    if (!shared.create()) return 2;
    // Logo/loading/main menu exist before SQF can classify a display. Keep
    // that entire startup path on the physical mouse from the first frame.
    a3vr::set_game_context(
        a3vr::game_context_ui | a3vr::game_context_mouse_ui);
    auto& tracker = a3vr::OpenXrTracker::instance();
    tracker.start();

    auto next_retry = std::chrono::steady_clock::now() + std::chrono::seconds(2);
    while (true) {
        shared.publish(tracker.snapshot(), tracker.status());
        // The game loads A3VRHybridCore_x64.dll through Arma's documented
        // extension interface (callExtension). The extension publishes its
        // render source PID through shared memory; adopt that PID only for
        // lifetime monitoring. Never write into another process or create a
        // remote thread to preload a DLL.
        if (parent == nullptr) {
            a3vr::SharedRenderFrame render{};
            if (shared.read_render(render)) {
                HANDLE game = OpenProcess(SYNCHRONIZE, FALSE, render.source_pid);
                if (game != nullptr) {
                    parent = game;
                    start_parent_watchdog(parent);
                }
            }
        }
        if (parent != nullptr && WaitForSingleObject(parent, 0) == WAIT_OBJECT_0)
            TerminateProcess(GetCurrentProcess(), 0);
        const auto now = std::chrono::steady_clock::now();
        if (!tracker.running() && now >= next_retry) {
            tracker.start();
            next_retry = now + std::chrono::seconds(2);
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
}
