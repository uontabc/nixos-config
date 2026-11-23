// Exercise the actual packaged script, including repeat runs and custom panels.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const source = fs.readFileSync(process.argv[2], "utf8");
const wallpaper = process.argv[3];
assert(!/@[a-zA-Z]+@/.test(source), "all placeholders must be substituted");

function widget(type) {
    return {
        type, config: {}, currentConfigGroup: [],
        writeConfig(key, value) {
            this.config[[...this.currentConfigGroup, key].join("/")] = value;
        }
    };
}
function makePanel() {
    const applets = [];
    return {
        widgets: () => applets,
        addWidget(type) {
            const applet = widget(type);
            applets.push(applet);
            return applet;
        }
    };
}
const plugins = [
    "org.kde.plasma.kickoff", "org.kde.plasma.icontasks",
    "org.kde.plasma.systemtray", "org.kde.plasma.digitalclock"
];
for (const screens of [1, 2]) {
    for (const existingCount of [0, 1, 2]) {
        const desktops = Array.from({ length: screens }, () => widget("org.kde.desktopcontainment"));
        const panels = Array.from({ length: existingCount }, makePanel);
        if (existingCount) {
            panels[0].addWidget("org.kde.plasma.notes");
            panels[0].addWidget("org.kde.plasma.icontasks");
        }
        const untouchedPanel = existingCount > 1 ? JSON.stringify(panels[1]) : null;
        const context = vm.createContext({
            currentActivity: () => "test-activity",
            desktopsForActivity(activity) {
                assert.equal(activity, "test-activity");
                return desktops;
            },
            panels: () => panels,
            Panel: function () {
                const panel = makePanel();
                panels.push(panel);
                return panel;
            }
        });
        for (let run = 0; run < 3; ++run) {
            vm.runInContext(source, context, { timeout: 1000 });
            assert.equal(panels.length, Math.max(1, existingCount));
            const panel = panels[0];
            assert.equal(panel.location, "bottom");
            assert.equal(panel.height, 48);
            assert.equal(panel.alignment, "center");
            assert.equal(panel.floating, true);
            assert.equal(panel.opacity, "translucent");
            assert.equal(panel.lengthMode, "fit");
            assert.equal(panel.hiding, "none");
            const widgets = panel.widgets();
            for (const type of plugins) {
                assert.equal(widgets.filter(w => w.type === type).length, 1, type);
            }
            if (existingCount) {
                assert.equal(widgets.filter(w => w.type === "org.kde.plasma.notes").length, 1);
            }
            if (untouchedPanel !== null) {
                assert.equal(JSON.stringify(panels[1]), untouchedPanel);
            }
            const tasks = widgets.find(w => w.type === "org.kde.plasma.icontasks");
            assert.deepEqual(Array.from(tasks.config["General/launchers"]), [
                "applications:com.mitchellh.ghostty.desktop",
                "applications:org.kde.dolphin.desktop",
                "applications:zen-beta.desktop"
            ]);
            const clock = widgets.find(w => w.type === "org.kde.plasma.digitalclock");
            assert.equal(clock.config["Appearance/showDate"], true);
            assert.equal(clock.config["Appearance/customDateFormat"], "M/d ddd");
            for (const desktop of desktops) {
                assert.equal(desktop.wallpaperPlugin, "org.kde.image");
                assert.equal(desktop.config["Wallpaper/org.kde.image/General/Image"], wallpaper);
                assert.equal(desktop.config["Wallpaper/org.kde.image/General/FillMode"], 2);
            }
        }
    }
}
console.log("Plasma layout: single/dual screen, idempotence, custom widgets/panels: OK");
