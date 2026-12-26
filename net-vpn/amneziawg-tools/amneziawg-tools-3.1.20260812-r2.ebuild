# Copyright 2026 Gentoo Authors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit shell-completion systemd toolchain-funcs

DESCRIPTION="AmneziaWG configuration utilities awg and awg-quick"
HOMEPAGE="https://github.com/amnezia-vpn/amneziawg-tools"
SRC_URI="https://github.com/amnezia-vpn/${PN}/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="GPL-2"
SLOT="0"
KEYWORDS="~amd64"
IUSE="+awg-quick"

RDEPEND="
	awg-quick? (
		app-shells/bash
		sys-apps/iproute2
		sys-process/procps
		virtual/resolvconf
		|| ( net-firewall/nftables net-firewall/iptables )
	)
"

PATCHES=( "${FILESDIR}/${P}-explicit-root.patch" )

src_prepare() {
	default
	# Keep upstream's completions and examples in sync with awg-quick's parser.
	sed -i -E -e 's/\bwg\b/awg/g' -e 's/(\\f[IB])wg\b/\1awg/g' \
		-e 's/^\.TH WG/.TH AWG/' \
		-e 's:/etc/wireguard:/etc/amnezia/amneziawg:g' \
		src/completion/wg{,-quick}.bash-completion src/man/wg{,-quick}.8 || die
	sed -i 's:/etc/amnezia/INTERFACE:/etc/amnezia/amneziawg/INTERFACE:' \
		src/wg-quick/linux.bash || die
}

src_compile() {
	emake -C src CC="$(tc-getCC)" RUNSTATEDIR="${EPREFIX}/run" \
		WIREGUARD_TOOLS_VERSION="${PV}"
}

src_test() {
	./src/wg --version || die
	if use awg-quick; then
		bash -n src/wg-quick/linux.bash || die
		bash src/wg-quick/linux.bash --help > /dev/null 2>&1 || die
	fi
}

src_install() {
	emake -C src install DESTDIR="${D}" PREFIX="${EPREFIX}/usr" \
		SYSCONFDIR="${EPREFIX}/etc" \
		WITH_BASHCOMPLETION=yes BASHCOMPDIR="$(get_bashcompdir)" \
		WITH_SYSTEMDUNITS=yes SYSTEMDUNITDIR="$(systemd_get_systemunitdir)" \
		WITH_WGQUICK="$(usex awg-quick)"
	if use awg-quick; then
		keepdir /etc/amnezia/amneziawg
		fperms 0700 /etc/amnezia/amneziawg
		newinitd "${FILESDIR}/awg-quick.initd" awg-quick
	fi
}
