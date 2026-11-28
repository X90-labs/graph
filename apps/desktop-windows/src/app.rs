use gpui_kit::{application, assets, component::Theme};
use tracing_subscriber::EnvFilter;

use crate::{config::Config, ui};

/// Starts the native application and blocks until the last window closes.
pub fn run() {
    init_tracing();
    let config = Config::from_env();
    tracing::info!(api_base_url = %config.api_base_url, "starting Graph desktop");

    application().with_assets(assets::Assets).run(|cx| {
        gpui_kit::init(cx);
        // `init` selects the light theme; follow the operating system instead.
        Theme::sync_system_appearance(None, cx);

        cx.on_window_closed(|cx, _window_id| {
            if cx.windows().is_empty() {
                cx.quit();
            }
        })
        .detach();

        if let Err(error) = ui::window::open(cx) {
            tracing::error!(%error, "failed to open the main window");
            cx.quit();
            return;
        }
        cx.activate(true);
    });
}

/// `RUST_LOG` overrides the default filter.
fn init_tracing() {
    let default = if cfg!(debug_assertions) {
        "info,graph_desktop_windows=debug"
    } else {
        "info"
    };
    let filter = EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new(default));
    tracing_subscriber::fmt().with_env_filter(filter).init();
}
