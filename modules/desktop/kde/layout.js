// Shared first-login / opt-in live layout. Never delete panels or user widgets.
// Running this more than once must not add another panel or duplicate applets.
var desktopList = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopList.length; ++i) {
    var desktop = desktopList[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", "@wallpaper@");
    desktop.writeConfig("FillMode", 2); // Crop, preserving the image's aspect ratio.
}

var existingPanels = panels();
var panel = existingPanels.length ? existingPanels[0] : new Panel();
panel.location = "bottom";
panel.height = 48;
panel.alignment = "center";
panel.lengthMode = "fit";
panel.hiding = "none";
panel.floating = true;
panel.opacity = "translucent";

function ensureWidget(plugin) {
    var widgets = panel.widgets();
    for (var j = 0; j < widgets.length; ++j) {
        if (widgets[j].type === plugin) {
            return widgets[j];
        }
    }
    return panel.addWidget(plugin);
}

var launcher = ensureWidget("org.kde.plasma.kickoff");
launcher.currentConfigGroup = ["Shortcuts"];
launcher.writeConfig("global", "Alt+F1");

var tasks = ensureWidget("org.kde.plasma.icontasks");
tasks.currentConfigGroup = ["General"];
tasks.writeConfig("launchers", [
    "applications:com.mitchellh.ghostty.desktop",
    "applications:org.kde.dolphin.desktop",
    "applications:zen-beta.desktop"
]);

ensureWidget("org.kde.plasma.systemtray");
var clock = ensureWidget("org.kde.plasma.digitalclock");
clock.currentConfigGroup = ["Appearance"];
clock.writeConfig("showDate", true);
clock.writeConfig("dateFormat", "custom");
clock.writeConfig("customDateFormat", "M/d ddd");
