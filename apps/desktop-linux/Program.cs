var application = Adw.Application.New(
    "com.graph.desktop",
    Gio.ApplicationFlags.FlagsNone
);

application.OnActivate += (_, _) =>
{
    var window = Adw.ApplicationWindow.New(application);

    window.Title = "Graph Research Labs";
    window.SetDefaultSize(520, 320);

    var root = Gtk.Box.New(Gtk.Orientation.Vertical, 0);
    var header = Adw.HeaderBar.New();

    var description = Gtk.Label.New("Starter environment ready.");
    description.SetVexpand(true);
    description.AddCssClass("dim-label");

    root.Append(header);
    root.Append(description);

    window.SetContent(root);
    window.Present();
};

return application.RunWithSynchronizationContext(null);
