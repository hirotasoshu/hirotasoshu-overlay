# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=9

inherit go-module optfeature

DESCRIPTION="Unofficial terminal client for Yandex Music"
HOMEPAGE="https://github.com/DECE2183/yamusic-tui"
SRC_URI="
	https://github.com/DECE2183/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz
	https://github.com/DECE2183/${PN}/releases/download/v${PV}/${PN}-vendor.tar.gz
		-> ${P}-vendor.tar.gz
"

LICENSE="GPL-3 Apache-2.0 BSD BSD-2 MIT"
SLOT="0"
KEYWORDS="~amd64"
IUSE="external-link +mpris"

DEPEND="media-libs/alsa-lib"
RDEPEND="
	${DEPEND}
	app-misc/ca-certificates
	mpris? ( sys-apps/dbus )
"
BDEPEND="virtual/pkgconfig"

src_unpack() {
	unpack "${P}.tar.gz"
	# Upstream's second archive contains ./vendor at its root.
	cd "${S}" || die
	unpack "${P}-vendor.tar.gz"
}

src_compile() {
	local args=( -mod=vendor -trimpath )
	use mpris || args+=( -tags=nomedia )
	use external-link && args+=( -ldflags=-linkmode=external )
	ego build "${args[@]}" -o "${PN}" .
}

src_install() {
	dobin "${PN}"
	dosym "${PN}" /usr/bin/yamusic
	einstalldocs
}

pkg_postinst() {
	optfeature "copying links to the clipboard" gui-apps/wl-clipboard x11-misc/xclip x11-misc/xsel
}
