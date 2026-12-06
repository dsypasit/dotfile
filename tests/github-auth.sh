#!/usr/bin/env bash
set -eu
repo="$(cd "$(dirname "$0")/.." && pwd)"
home="$(mktemp -d)"
trap 'rm -rf "$home"' EXIT
for method in gh ssh; do
	output="$(HOME="$home" DOTFILE_OS=macos bash "$repo/install.sh" --dry-run --github "$method")"
	case "$method" in
	gh) echo "$output" | grep -F 'url.https://github.com/.insteadOf=git@github.com:' >/dev/null ;;
	ssh) echo "$output" | grep -F 'submodule update --init nvim' >/dev/null
		if echo "$output" | grep -F 'url.https://github.com/.insteadOf=git@github.com:' >/dev/null; then exit 1; fi ;;
	esac
done
if HOME="$home" DOTFILE_OS=macos bash "$repo/install.sh" --dry-run --github invalid >/dev/null 2>&1; then exit 1; fi
echo 'GitHub method tests passed'
