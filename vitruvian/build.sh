#!/bin/sh
# EFL for Vitruvian, in its own prefix so that Debian's EFL packages are left alone. Run from the source folder; needs
# the development packages of the dependencies in the Haiku recipe (haiku/*.recipe), and V\OS's own headers.
#   vitruvian/build.sh [DESTDIR]
set -e
P=/usr/lib/efl-vitruvian
export CXXFLAGS="$(pkg-config --cflags vos)" LDFLAGS="-Wl,-rpath,$P/lib -lroot"
[ -f build/build.ninja ] || meson setup build --prefix=$P --libdir=lib --sysconfdir=$P/etc --buildtype=release \
	-Dbuild-tests=false -Dbuild-examples=false -Dnls=false -Dsystemd=false -Dx11=false -Dwl=false -Dfb=false \
	-Ddrm=false -Dbuffer=false -Dinput=false -Deeze=false -Dphysics=false -Davahi=false -Dlibmount=false \
	-Dopengl=none -Dsdl=false -Daudio=true -Dgstreamer=true -Dpulseaudio=false -Dpipewire=false \
	-Dedje-sound-and-video=true -Dlua-interpreter=luajit -Dbindings= \
	-Devas-loaders-disabler=pdf,ps,raw,rsvg,xcf,gst,json,avif,heif,jxl
ninja -C build
[ -z "${1:-}" ] || DESTDIR=$1 meson install -C build --no-rebuild
