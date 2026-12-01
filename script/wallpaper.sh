#!/usr/bin/env bash
set -euo pipefail

type=${1:-image}
path=${2:-${REPO_DIR:?REPO_DIR is required}/static_file/wallpaper}
unit=myos-wallpaper.service
state=${XDG_STATE_HOME:-$HOME/.local/state}/myos-wallpaper-last
notify() { notify-send -a Wallpaper -t 2000 -- "$1" "${2:-}" 2>/dev/null || noctalia msg notification-show "$1" "${2:-}" >/dev/null 2>&1 || true; }
case $type in image|video) ;; *) printf 'Type must be image or video\n' >&2; exit 2 ;; esac
[[ -e $path ]] || { printf 'Wallpaper path not found: %s\n' "$path" >&2; exit 1; }
path=$(realpath -e -- "$path")
exec 9>"${XDG_RUNTIME_DIR:?XDG_RUNTIME_DIR is required}/wallpaper.lock"
flock -n 9 || exit 0
previous=; [[ -r $state ]] && previous=$(<"$state")
if [[ -d $path ]]; then
    shopt -s nullglob nocaseglob
    files=() choices=()
    for file in "$path"/*; do
        [[ -f $file && -s $file ]] || continue
        case ${file,,} in *.jpg|*.jpeg|*.png|*.webp|*.bmp) kind=image ;; *.mp4|*.webm|*.mkv|*.mov|*.m4v|*.avi|*.gif) kind=video ;; *) continue ;; esac
        [[ $kind == "$type" ]] || continue
        files+=("$file")
        [[ -n $previous && $file -ef $previous ]] || choices+=("$file")
    done
    if ((${#choices[@]} == 0)); then
        if ((${#files[@]} == 1)) && [[ -n $previous && ${files[0]} -ef $previous ]] && systemctl --user is-active --quiet "$unit"; then notify '只有一个壁纸无法切换'; exit 0; fi
        choices=("${files[@]}")
    fi
    ((${#choices[@]})) || { printf 'No %s wallpaper found in %s\n' "$type" "$path" >&2; exit 1; }
    file=${choices[RANDOM % ${#choices[@]}]}
else
    file=$path
    case ${file,,} in *.jpg|*.jpeg|*.png|*.webp|*.bmp) type=image ;; *.mp4|*.webm|*.mkv|*.mov|*.m4v|*.avi|*.gif) type=video ;; *) printf 'Unsupported wallpaper: %s\n' "$file" >&2; exit 2 ;; esac
fi
[[ -r $file && -s $file ]] || { printf 'Cannot read wallpaper: %s\n' "$file" >&2; exit 1; }
if [[ $type == image ]]; then cmd=(swaybg -i "$file" -m fill); message='图片地址切换成功'; else cmd=(mpvpaper -p -o 'no-audio loop' ALL "$file"); message='视频壁纸切换成功'; fi
systemctl --user stop "$unit" 2>/dev/null || true
systemd-run --user --quiet --collect --unit="$unit" --service-type=exec --setenv="WAYLAND_DISPLAY=${WAYLAND_DISPLAY:?WAYLAND_DISPLAY is required}" -p PartOf=graphical-session.target -p KillMode=control-group -p TimeoutStopSec=1s -- "${cmd[@]}"
systemctl --user is-active --quiet "$unit" || { printf 'Wallpaper failed to start: %s\n' "$file" >&2; exit 1; }
mkdir -p -- "$(dirname -- "$state")"
printf '%s' "$file" >"$state.tmp" && mv -f -- "$state.tmp" "$state"
notify "$message" "$file"
