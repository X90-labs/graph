# Graph for Windows

Native Windows application written in Rust with GPUI through GPUI Kit. It opens
one 1280 × 800 resizable window titled "Graph Research Labs" with native window
controls, and follows the system light or dark theme. It starts without Docker, a
database, a network, or any backend.

```powershell
cargo run -p graph-desktop-windows
cargo build --release -p graph-desktop-windows --target x86_64-pc-windows-msvc --locked
```

| File | Role |
| --- | --- |
| `src/main.rs` | Entry point; hides the console in release builds |
| `src/app.rs` | Logging, GPUI Kit initialization, theme, window lifecycle |
| `src/config.rs` | Reads `API_BASE_URL` (default `http://127.0.0.1:8080`); opens no connection |
| `src/ui/window.rs` | Opens the window and renders the title |

Setup, what each check proves, and troubleshooting:
[Windows desktop guide](../../docs/development/desktop-windows.md).
