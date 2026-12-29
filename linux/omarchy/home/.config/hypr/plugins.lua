-- Third-party compositor plugins.

-- Cua Hyprland plugin: lets Cua Driver (computer-use) inject pointer/keyboard
-- on native Wayland through the compositor's protocol. Omarchy packages the
-- module pinned to the installed Hyprland ABI (cua-hyprland-plugin).
-- Transport stays off unless enabled below; the module itself is loaded by
-- the package's loader (cua-hyprland-plugin-load) or the declaration below
-- once the package is installed.
hl.config({ plugin = { cua = { enabled = true } } })

-- Declared on every evaluation (never guarded): Hyprland reconciles loaded
-- modules after each config evaluation.
hl.plugin.load("/usr/lib/cua/hyprland/cua-hyprland-plugin.so")
