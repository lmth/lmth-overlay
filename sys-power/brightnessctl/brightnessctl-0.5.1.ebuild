# Copyright 2024 lmth and contributors
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit udev

DESCRIPTION="Read and control device brightness (backlight, LEDs)"
HOMEPAGE="https://github.com/Hummer12007/brightnessctl"
SRC_URI="https://github.com/Hummer12007/brightnessctl/archive/refs/tags/${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64 ~arm64 ~x86"
IUSE="systemd"

RDEPEND="
	systemd? ( sys-apps/systemd:= )
	!systemd? ( virtual/udev )
"
DEPEND="${RDEPEND}"

src_compile() {
	local myemakeargs=()
	use systemd && myemakeargs+=( ENABLE_SYSTEMD=1 )
	emake "${myemakeargs[@]}"
}

src_install() {
	local myemakeargs=(
		DESTDIR="${D}"
		PREFIX="${EPREFIX}/usr"
	)
	if use systemd; then
		myemakeargs+=( ENABLE_SYSTEMD=1 INSTALL_UDEV_RULES=0 )
	else
		myemakeargs+=( INSTALL_UDEV_RULES=1 UDEVDIR="$(get_udevdir)/rules.d" )
	fi
	emake install "${myemakeargs[@]}"
}

pkg_postinst() {
	udev_reload
	if ! use systemd; then
		elog "To use brightnessctl without sudo, ensure your user is in the 'video' group:"
		elog "  usermod -aG video \$USER"
		elog "Then log out and back in."
	fi
}
