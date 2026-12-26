# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit git-r3 linux-mod-r1

DESCRIPTION="AmneziaWG Linux kernel module"
HOMEPAGE="https://github.com/amnezia-vpn/amneziawg-linux-kernel-module"
EGIT_REPO_URI="https://github.com/amnezia-vpn/amneziawg-linux-kernel-module.git"

LICENSE="GPL-2"
SLOT="0"
IUSE="debug"

CONFIG_CHECK="NET INET NET_UDP_TUNNEL DST_CACHE CRYPTO_ALGAPI"

src_compile() {
	local modlist=( amneziawg=net:src::module )
	# Let src/version.h supply the version instead of the Makefile's hardcoded 1.0.0.
	local modargs=( KERNELDIR="${KV_OUT_DIR}" WIREGUARD_VERSION= )
	use debug && modargs+=( CONFIG_AMNEZIAWG_DEBUG=y )
	linux-mod-r1_src_compile
}
