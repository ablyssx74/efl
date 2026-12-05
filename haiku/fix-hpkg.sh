#!/bin/sh
# Lowers the Haiku version a built package asks for, so that it installs on RenkuOS too (its base is hrev60072).
# HaikuPorter writes the version of the system it builds on into that requirement, whatever the recipe says, so this is
# run on the finished packages, on Haiku:
#
#     sh haiku/fix-hpkg.sh efl-*.hpkg
#
# Only the package information changes; each file is replaced. Raise MINIMUM if the program ever comes to need
# something newer, and try the package on the older system after every build.
MINIMUM=r1~beta6_hrev60072-1

[ $# -gt 0 ] || { echo "usage: $0 package.hpkg..." >&2; exit 1; }
for package in "$@"; do
	case $package in /*) ;; *) package=$PWD/$package ;; esac
	[ -f "$package" ] || { echo "$package: no such file" >&2; exit 1; }
	work=$(mktemp -d "$package.XXXXXX") || exit 1
	if package extract -C "$work" "$package" > /dev/null \
		&& grep -q '^[[:space:]]*haiku >= ' "$work/.PackageInfo" \
		&& sed -i "s/^\([[:space:]]*\)haiku >= .*/\1haiku >= $MINIMUM/" "$work/.PackageInfo" \
		&& (cd "$work" && package create -q "$work.new") \
		&& mv "$work.new" "$package"; then
		rm -rf "$work"
		echo "$package: now asks for haiku >= $MINIMUM"
	else
		rm -rf "$work" "$work.new"
		echo "$package: not changed (no \"haiku >=\" requirement, or packaging failed)" >&2
		exit 1
	fi
done
