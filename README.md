# hirotasoshu Gentoo overlay

Source ebuilds for Gentoo Linux on amd64. The release packages are keyworded
`~amd64`. Portage verifies the downloaded archives against the Manifests.

| Package | Source | USE flags |
| --- | --- | --- |
| `www-client/glide` | [Glide 0.1.67a](https://github.com/glide-browser/glide/releases/tag/0.1.67a), based on Firefox 162.0b5 | `clang`, `lto`, `pgo`, `jumbo-build`, `wayland`, `X`, `hwaccel`, `wasm-sandbox`, `eme-free`, `gmp-autoupdate`, `openh264` |
| `media-sound/yamusic-tui` | [yamusic-tui v0.8.0](https://github.com/DECE2183/yamusic-tui/releases/tag/v0.8.0) and its vendored Go dependencies | `mpris`, `external-link` |
| `net-vpn/amneziawg-modules` | [Kernel module v3.1.20261113-02](https://github.com/amnezia-vpn/amneziawg-linux-kernel-module/tree/v3.1.20261113-02) or upstream Git via `9999` | `debug`, standard `linux-mod-r1` flags |
| `net-vpn/amneziawg-tools` | [Tools v3.1.20260812](https://github.com/amnezia-vpn/amneziawg-tools/releases/tag/v3.1.20260812) | `awg-quick` |

## Installation

Run the following as root with `app-eselect/eselect-repository` installed.

```sh
eselect repository add hirotasoshu git https://github.com/hirotasoshu/hirotasoshu-overlay.git
emaint sync -r hirotasoshu
```

On stable amd64, add the following entries to `/etc/portage/package.accept_keywords`
for the packages you want.

```text
www-client/glide::hirotasoshu ~amd64
media-sound/yamusic-tui::hirotasoshu ~amd64
net-vpn/amneziawg-modules::hirotasoshu ~amd64
net-vpn/amneziawg-tools::hirotasoshu ~amd64
```

Example `/etc/portage/package.use` entries for a Wayland desktop with PipeWire
and its PulseAudio compatibility service.

```text
www-client/glide::hirotasoshu clang lto pgo jumbo-build wayland -X dbus pulseaudio system-pipewire hwaccel openh264 gmp-autoupdate -eme-free hardened wasm-sandbox
media-sound/yamusic-tui::hirotasoshu mpris external-link
net-vpn/amneziawg-tools::hirotasoshu awg-quick
```

Inspect the dependency plan and build the desired packages.

```sh
emerge -av www-client/glide::hirotasoshu
emerge -av media-sound/yamusic-tui::hirotasoshu
emerge -av net-vpn/amneziawg-modules::hirotasoshu net-vpn/amneziawg-tools::hirotasoshu
```

## Glide

The ebuild uses the patched source tree from the official release, Gentoo's
Firefox patch set, and the system Rust and C/C++ toolchains. Portage manages
browser updates. The bundled Gecko build system handles LTO and PGO.
With Clang, `lto` selects cross-language ThinLTO. `pgo` requires `jumbo-build`
and runs an instrumented browser before the final build. Budget extra time,
memory and disk space. Set machine-specific compiler flags and parallelism
through `package.env`.

With `wayland`, Glide 0.1.67a-r1 includes the
[Mozilla fix for bug 2083037](https://bugzilla.mozilla.org/show_bug.cgi?id=2083037).
It prevents black video with native compositing on systems where the
Wayland compositor does not advertise the required DMA-BUF formats.
The ebuild leaves the choice of compositor to the browser.

Keep `-eme-free gmp-autoupdate` for EME and Widevine support. Enable DRM in
the browser settings to allow a separate CDM download on supported platforms.
OpenH264 is a separate plugin.

When switching from a binary install, close the running browser and launch
`/usr/bin/glide -P` to select the existing profile. Check the browser version
and back up the profile before switching. A local launcher may take precedence
over `/usr/bin/glide`.

## yamusic-tui

Both `yamusic` and `yamusic-tui` start the client. MPRIS is enabled by
default. Disabling it passes `-tags=nomedia`. The `external-link` flag passes
`-ldflags=-linkmode=external`.

## AmneziaWG

Select a configured kernel build tree before emerging the module. Rebuild
the module for each new kernel. The normal ebuild follows a fixed upstream
tag. To opt into upstream Git, add this exact line to `package.accept_keywords`
and explicitly emerge the version.

```text
=net-vpn/amneziawg-modules-9999::hirotasoshu **
```

The tools package installs `awg` plus `awg-quick` by default, with OpenRC
and systemd service files. Store an interface configuration such as
`awg0.conf` under `/etc/amnezia/amneziawg/` with mode 0600. Run
`awg-quick up awg0` and `awg-quick down awg0` as root. There is no automatic
invocation of sudo. Installation leaves network interfaces untouched.

## License

Overlay packaging is distributed under GPL-2. The Glide ebuild and browser
preferences are adapted from [Gentoo's Firefox packaging](https://gitweb.gentoo.org/repo/gentoo.git/tree/www-client/firefox).
Upstream software retains its respective licenses.
