// Release builds on Windows use the GUI subsystem so no console window opens.
// Debug builds keep the console for tracing output.
#![cfg_attr(all(windows, not(debug_assertions)), windows_subsystem = "windows")]

mod app;
mod config;
mod ui;

fn main() {
    app::run();
}
