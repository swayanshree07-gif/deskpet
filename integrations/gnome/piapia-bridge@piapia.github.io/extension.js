// PiaPia bridge: tells PiaPia where your windows and cursor are, because Wayland won't tell apps that.
// Read-only: it never moves, focuses or changes anything. Writes a small JSON file 30 times a second,
// only when something changed: $XDG_RUNTIME_DIR/piapia/windows.json (RAM only, gone at logout).
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';

const TERMINALS = /terminal|ptyxis|kgx|console|kitty|alacritty|wezterm|konsole|tilix|terminator|xterm|foot|ghostty|blackbox|warp/i;
const OWN_TITLE = 'PiaPia';

export default class PiaPiaBridge extends Extension {
    enable() {
        this._dir = GLib.build_filenamev([GLib.get_user_runtime_dir(), 'piapia']);
        GLib.mkdir_with_parents(this._dir, 0o700);
        this._path = GLib.build_filenamev([this._dir, 'windows.json']);
        this._last = '';
        this._timer = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 33, () => {
            try {
                this._tick();
            } catch (e) {
                // never let a hiccup here bother the shell
            }
            return GLib.SOURCE_CONTINUE;
        });
    }

    disable() {
        if (this._timer) {
            GLib.source_remove(this._timer);
            this._timer = 0;
        }
        try {
            GLib.unlink(this._path);
        } catch (e) {}
        this._last = '';
    }

    _tick() {
        const ws = global.workspace_manager.get_active_workspace();
        const focus = global.display.get_focus_window();
        const wins = [];
        for (const actor of global.get_window_actors()) {          // bottom -> top
            const w = actor.get_meta_window();
            if (!w || w.minimized || !w.showing_on_its_workspace() || !w.located_on_workspace(ws))
                continue;
            const type = w.get_window_type();
            if (type !== Meta.WindowType.NORMAL && type !== Meta.WindowType.DIALOG && type !== Meta.WindowType.MODAL_DIALOG)
                continue;
            if (w.get_title() === OWN_TITLE)
                continue;
            const r = w.get_frame_rect();
            const cls = `${w.get_wm_class() || ''} ${w.get_gtk_application_id() || ''}`;
            wins.push({
                id: w.get_id(), x: r.x, y: r.y, w: r.width, h: r.height,
                focus: w === focus, term: TERMINALS.test(cls),
                max: w.get_maximized() === Meta.MaximizeFlags.BOTH || w.is_fullscreen(),
            });
        }
        const [px, py] = global.get_pointer();
        const json = JSON.stringify({pointer: [px, py], windows: wins});
        if (json === this._last)
            return;
        this._last = json;
        GLib.file_set_contents(this._path, json);
    }
}
