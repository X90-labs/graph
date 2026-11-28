use gpui_kit::{
    App, AppContext, Bounds, Context, IntoElement, ParentElement, Render, Styled, TitlebarOptions,
    Window, WindowBounds, WindowOptions, component::ActiveTheme, component::label::Label, div, px,
    size,
};

const WINDOW_TITLE: &str = "Graph Research Labs";
const WINDOW_WIDTH: f32 = 1280.0;
const WINDOW_HEIGHT: f32 = 800.0;

/// Opens the main window, centered, with native decorations and resizing.
pub fn open(cx: &mut App) -> gpui_kit::Result<()> {
    let bounds = Bounds::centered(None, size(px(WINDOW_WIDTH), px(WINDOW_HEIGHT)), cx);
    let options = WindowOptions {
        window_bounds: Some(WindowBounds::Windowed(bounds)),
        titlebar: Some(TitlebarOptions {
            title: Some(WINDOW_TITLE.into()),
            ..Default::default()
        }),
        ..Default::default()
    };
    gpui_kit::open_window(options, cx, |_, cx| cx.new(|_| Welcome))?;
    Ok(())
}

/// The only screen at this stage: the product name and its tagline.
struct Welcome;

impl Render for Welcome {
    fn render(&mut self, _window: &mut Window, cx: &mut Context<Self>) -> impl IntoElement {
        let theme = cx.theme();
        div()
            .flex()
            .flex_col()
            .size_full()
            .items_center()
            .justify_center()
            .gap_2()
            .bg(theme.background)
            .child(
                Label::new(WINDOW_TITLE)
                    .text_size(px(48.0))
                    .text_color(theme.foreground),
            )
            .child(Label::new("Starter environment ready.").text_color(theme.muted_foreground))
    }
}
