#!/bin/bash
set -u

TOP="${ANDROID_BUILD_TOP:-$(cd "$(dirname "$0")/../../../.." && pwd)}"
HERE="$(cd "$(dirname "$0")" && pwd)"

apply_dir() {
    src="$1"
    dir="$2"
    if [ ! -d "${src}" ]; then
        echo "apply.sh: ${src} is missing" >&2
        exit 1
    fi

    local patches=()
    local p
    for p in "${dir}"/*.patch; do
        [ -e "${p}" ] || continue
        patches+=("${p}")
    done
    if [ "${#patches[@]}" -eq 0 ]; then
        return 0
    fi

    # Copy every file touched by this patch series into a scratch tree so an
    # already-applied series can be verified by reverse-applying newest first.
    local tmp
    tmp="$(mktemp -d)" || exit 1
    local entry rel
    local -A seen=()
    for p in "${patches[@]}"; do
        while IFS= read -r -d '' entry; do
            rel="${entry#*$'\t'*$'\t'}"
            if [ -z "${rel}" ] || [ -n "${seen[${rel}]+x}" ]; then
                continue
            fi
            seen["${rel}"]=1
            if [ -e "${src}/${rel}" ] || [ -L "${src}/${rel}" ]; then
                mkdir -p "${tmp}/$(dirname "${rel}")" || { rm -rf "${tmp}"; exit 1; }
                cp -P -- "${src}/${rel}" "${tmp}/${rel}" || { rm -rf "${tmp}"; exit 1; }
            fi
        done < <(git -C "${src}" apply --numstat -z "${p}" 2>/dev/null)
    done

    local series_applied=1
    local i
    for (( i=${#patches[@]}-1; i>=0; i-- )); do
        if ! git -C "${tmp}" apply -R "${patches[$i]}" 2>/dev/null; then
            series_applied=0
            break
        fi
    done
    rm -rf "${tmp}"

    if [ "${series_applied}" -eq 1 ]; then
        for p in "${patches[@]}"; do
            echo "already applied $(basename "${p}")"
        done
        return 0
    fi

    local name
    for p in "${patches[@]}"; do
        name="$(basename "${p}")"
        if git -C "${src}" apply --check "${p}" 2>/dev/null; then
            git -C "${src}" apply "${p}" || exit 1
            echo "applied ${name}"
        elif git -C "${src}" apply --check --reverse "${p}" 2>/dev/null; then
            echo "already applied ${name}"
        else
            echo "apply.sh: cannot apply ${name} in ${src}" >&2
            exit 1
        fi
    done
}

apply_dir "${TOP}/build/make" "${HERE}/build_make"
apply_dir "${TOP}/bootable/recovery" "${HERE}/bootable_recovery"
apply_dir "${TOP}/system/core" "${HERE}/system_core_debuggerd"
apply_dir "${TOP}/system/update_engine" "${HERE}/system_update_engine"
