PKG_CODE="SSTdiffu"
VERSION="3.12"
URL="https://ftpmirror.gnu.org/gnu/diffutils/diffutils-3.12.tar.xz"
SHA256="7c8b7f9fc8609141fdea9cece85249d308624391ff61dedaf528fcb337727dfd"

build_diffutils() {
    banner "Building: diffutils ${VERSION}"
    local dest="${STAGING}/diffutils"
    rm -rf "$dest" "${WORK}/diffutils-${VERSION}"

    download "${URL}" "${SOURCES}/diffutils-${VERSION}.tar.xz"
    verify_sha256 "${SOURCES}/diffutils-${VERSION}.tar.xz" "${SHA256}"
    cd "$WORK" && tar xf "${SOURCES}/diffutils-${VERSION}.tar.xz"

    # gl_cv_func_strcasecmp_works=yes comes from sst-config.cache
    # (Solaris 7's strcasecmp is reliable for the gnulib probe).
    std_cross_build diffutils "${WORK}/diffutils-${VERSION}" "$dest" --disable-year2038 \
        --disable-nls

    pkg_staging "${PKG_CODE}" "${VERSION}" "${dest}" "${PACKAGES_DIR}/diffutils"
}
