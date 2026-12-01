#!/usr/bin/env bash
set -eu

fail() { printf '%s\n' "$1" >&2; exit 1; }
notify() { exec 9>&-; notify-send -a Wallpaper -t 2000 -- "$@" 2>/dev/null || true; }
images='\.(jpe?g|png|webp|bmp)$'
videos='\.(mp4|webm|mkv|mov|m4v|avi|gif)$'
(( $# <= 2 )) || fail 'Usage: wallpaper.sh [static|dynamic] [directory|file]'
case ${1:-static} in
    static) pattern=$images ;;
    dynamic) pattern=$videos ;;
    *) fail 'Type must be static or dynamic' ;;
esac
path=$(realpath -e -- "${2:-${REPO_DIR:?REPO_DIR is required}/static_file/wallpaper}")
unit=myos-wallpaper.service
state=${XDG_STATE_HOME:-$HOME/.local/state}/myos-wallpaper-last
exec 9>"${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is required}/wallpaper.lock"
flock -n 9 || exit 0

file=$path
if [[ -d $path ]]; then
    choices=() previous='' file=''
    [[ ! -r $state ]] || previous=$(<"$state")
    for candidate in "$path"/*; do
        [[ ${candidate,,} =~ $pattern && -f $candidate && -r $candidate && -s $candidate ]] || continue
        if [[ $candidate -ef $previous ]]; then file=$candidate; else choices+=("$candidate"); fi
    done
    if ((${#choices[@]})); then
        file=${choices[RANDOM % ${#choices[@]}]}
    elif [[ -n $file ]] && systemctl --user is-active --quiet "$unit"; then
        notify '只有一个壁纸无法切换'
        exit 0
    fi
fi
[[ -f $file && -r $file && -s $file ]] || fail "No usable wallpaper: $path"
if [[ ${file,,} =~ $images ]]; then
    cmd=(swaybg -i "$file" -m fill) message='图片地址切换成功'
elif [[ ${file,,} =~ $videos ]]; then
    cmd=(mpvpaper -p -o 'no-audio loop' ALL "$file") message='视频壁纸切换成功'
else fail "Unsupported wallpaper: $file"; fi

: "${WAYLAND_DISPLAY:?WAYLAND_DISPLAY is required}"
systemctl --user stop "$unit" 2>/dev/null || true
systemd-run --user --quiet --collect --unit="$unit" --service-type=exec --expand-environment=no \
    --setenv="WAYLAND_DISPLAY=$WAYLAND_DISPLAY" -p PartOf=graphical-session.target -p TimeoutStopSec=1s -- "${cmd[@]}"
systemctl --user is-active --quiet "$unit" || fail "Wallpaper failed to start: $file"
mkdir -p -- "${state%/*}"
printf '%s\n' "$file" >"$state"
notify "$message" "$file"
