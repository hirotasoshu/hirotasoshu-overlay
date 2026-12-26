# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit linux-mod-r1

MY_PN="amneziawg-linux-kernel-module"
MY_PV="${PV/_p/-0}"

DESCRIPTION="AmneziaWG Linux kernel module"
HOMEPAGE="https://github.com/amnezia-vpn/amneziawg-linux-kernel-module"
SRC_URI="https://github.com/amnezia-vpn/${MY_PN}/archive/refs/tags/v${MY_PV}.tar.gz -> ${P}.tar.gz"
S="${WORKDIR}/${MY_PN}-${MY_PV}"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="debug"

CONFIG_CHECK="NET INET NET_UDP_TUNNEL DST_CACHE CRYPTO_ALGAPI"

src_compile() {
	local modlist=( amneziawg=net:src::module )
	# Override the Makefile's hardcoded 1.0.0, which takes precedence over version.h.
	local modargs=( KERNELDIR="${KV_OUT_DIR}" WIREGUARD_VERSION="${MY_PV}" )
	use debug && modargs+=( CONFIG_AMNEZIAWG_DEBUG=y )
	linux-mod-r1_src_compile
}
