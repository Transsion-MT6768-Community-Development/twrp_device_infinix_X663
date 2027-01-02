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

    # Copy every file touched by this patch series into a scratch tree so the
    # applied patch prefix can be verified by reverse-applying newest first.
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

    local -a applied=()
    local i
    for (( i=${#patches[@]}-1; i>=0; i-- )); do
        applied[$i]=0
        if git -C "${tmp}" apply -R "${patches[$i]}" 2>/dev/null; then
            applied[$i]=1
        fi
    done
    rm -rf "${tmp}"

    local applied_prefix=0
    while [ "${applied_prefix}" -lt "${#patches[@]}" ] && [ "${applied[${applied_prefix}]}" -eq 1 ]; do
        applied_prefix=$((applied_prefix + 1))
    done
    local prefix_only=1
    for (( i=applied_prefix; i<${#patches[@]}; i++ )); do
        if [ "${applied[$i]}" -eq 1 ]; then
            prefix_only=0
            break
        fi
    done

    local name
    for (( i=0; i<${#patches[@]}; i++ )); do
        p="${patches[$i]}"
        name="$(basename "${p}")"
        if [ "${prefix_only}" -eq 1 ]; then
            if [ "${i}" -lt "${applied_prefix}" ]; then
                echo "already applied ${name}"
                continue
            fi
            if git -C "${src}" apply --check "${p}" 2>/dev/null; then
                git -C "${src}" apply "${p}" || exit 1
                echo "applied ${name}"
                continue
            fi
            echo "apply.sh: cannot apply ${name} in ${src}" >&2
            exit 1
        fi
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
