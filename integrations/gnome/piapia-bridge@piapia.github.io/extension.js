// PiaPia bridge: tells PiaPia where your windows and cursor are, because Wayland won't tell apps that.
// Read-only: it never moves, focuses or changes anything. Writes a small JSON file 30 times a second,
// only when something changed. Also: whole seconds since your last key press or mouse move (never what you typed): $XDG_RUNTIME_DIR/piapia/windows.json (RAM only, gone at logout).
import GLib from 'gi://GLib';
import Meta from 'gi://Meta';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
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

    // Docks / taskbars (Ubuntu Dock, Dash to Dock, Dash to Panel) where they are on screen right now,
    // so PiaPia can step onto an auto-hiding one instead of being covered by it.
    _bars() {
        const out = [];
        for (const a of Main.uiGroup.get_children()) {
            if (!a.visible || !/dashtodock|dash-to-panel|panelbox|taskbar/i.test(a.name || ''))
                continue;
            let inner = a;                                       // the sliding part, if it has one
            while (inner.get_n_children && inner.get_n_children() === 1)
                inner = inner.get_first_child();
            const r = inner.get_transformed_extents();
            if (r.size.width > 0 && r.size.height > 0)
                out.push([Math.round(r.origin.x), Math.round(r.origin.y), Math.round(r.size.width), Math.round(r.size.height)]);
        }
        return out;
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
        let idle = -1;
        try {
            idle = Math.floor(global.backend.get_core_idle_monitor().get_idletime() / 1000);
        } catch (e) {}
        const json = JSON.stringify({pointer: [px, py], idle, bars: this._bars(), windows: wins});
        if (json === this._last)
            return;
        this._last = json;
        GLib.file_set_contents(this._path, json);
    }
}
