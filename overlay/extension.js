import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';
import {Extension, InjectionManager} from 'resource:///org/gnome/shell/extensions/extension.js';

const ATTACHED = '/sys/bus/serial/devices/serial1-0/attached';

function pogoAttached() {
    try {
        return new TextDecoder().decode(GLib.file_get_contents(ATTACHED)[1]).trim() === '1';
    } catch {
        // Unknown hardware state: leave GNOME's built-in behavior available.
        return false;
    }
}

function readAttribute(path) {
    return new TextDecoder().decode(GLib.file_get_contents(path)[1]).trim();
}

function externalKeyboardAttached() {
    let entries;
    try {
        entries = Gio.File.new_for_path('/sys/class/input').enumerate_children(
            'standard::name', Gio.FileQueryInfoFlags.NOFOLLOW_SYMLINKS, null);
        let entry;
        while ((entry = entries.next_file(null)) !== null) {
            const name = entry.get_name();
            if (!/^event[0-9]+$/.test(name))
                continue;
            try {
                const path = `/sys/class/input/${name}/device`;
                const bus = readAttribute(`${path}/id/bustype`);
                if (bus !== '0003' && bus !== '0005')
                    continue;
                const keys = readAttribute(`${path}/capabilities/key`).split(/\s+/);
                const bits = BigInt(`0x${keys.at(-1)}`);
                // Check that the device advertises KEY_A and KEY_Z. Never open event streams.
                const mask = (1n << 30n) | (1n << 44n);
                if ((bits & mask) === mask)
                    return true;
            } catch {
                // A device can disappear while enumerating it.
            }
        }
    } catch {
        return false;
    } finally {
        entries?.close(null);
    }
    return false;
}

function hardwareKeyboardAttached() {
    return pogoAttached() || externalKeyboardAttached();
}

export default class PogoScreenKeyboard extends Extension {
    enable() {
        const keyboard = Main.keyboard;
        if (typeof keyboard?._lastDeviceIsTouchscreen !== 'function' ||
            typeof keyboard?._syncEnabled !== 'function')
            return;

        this._keyboard = keyboard;
        this._attached = hardwareKeyboardAttached();
        this._inject = new InjectionManager();
        this._inject.overrideMethod(keyboard, '_lastDeviceIsTouchscreen', original => {
            const extension = this;
            return function () {
                return !extension._attached && original.call(this);
            };
        });
        keyboard._syncEnabled();
        this._timer = GLib.timeout_add(GLib.PRIORITY_DEFAULT, 750, () => {
            const attached = hardwareKeyboardAttached();
            if (attached !== this._attached) {
                this._attached = attached;
                keyboard._syncEnabled();
            }
            return GLib.SOURCE_CONTINUE;
        });
    }

    disable() {
        if (this._timer) {
            GLib.Source.remove(this._timer);
            this._timer = 0;
        }
        this._inject?.clear();
        this._inject = null;
        this._keyboard?._syncEnabled();
        this._keyboard = null;
    }
}
