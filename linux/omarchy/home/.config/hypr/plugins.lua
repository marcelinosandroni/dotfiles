-- Third-party compositor plugins.

-- Cua Hyprland plugin: enables Cua Driver (computer-use) to inject
-- pointer/keyboard on native Wayland. The module itself is loaded from
-- hyprland.lua (hl.plugin.load declaration there) so a config reload keeps it
-- declared. Built for the exact Hyprland ABI; Omarchy ships the matching
-- package `cua-hyprland-plugin`. Until that package is installed, hyprland.lua
-- points at a user-local copy of the same build
-- (~/.local/lib/cua-hyprland/cua-hyprland-plugin.so); once installed, point it
-- at /usr/lib/cua/hyprland/cua-hyprland-plugin.so and drop the user copy.

-- Trusted-local transport: opens the plugin's input endpoints. Driver still
-- checks permissions per call.
hl.config({ plugin = { cua = { enabled = true } } })
