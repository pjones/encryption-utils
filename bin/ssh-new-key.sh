#!/usr/bin/env bash

################################################################################
set -eu
set -o pipefail

################################################################################
function usage() {
  cat <<EOF
Usage: $(basename "$0") [options] -- [options for ssh-keygen]

  -c TXT  Use TXT as the key's comment
  -f NAME Use NAME as the prefix for the file name
  -F NAME Use NAME as the complete file name
  -h      This message

EOF
}

################################################################################
function main() {
  algo=ecdsa
  bits=521

  comment="$USER@$(hostname)"
  file_prefix="$(hostname)"
  file=

  while getopts "c:f:F:h" o; do
    case "${o}" in
    c)
      comment=$OPTARG
      ;;
    f)
      file_prefix=$OPTARG
      ;;
    F)
      file=$OPTARG
      ;;
    h)
      usage
      exit
      ;;
    *)
      exit 1
      ;;
    esac
  done

  shift $((OPTIND - 1))

  if [ -z "${file:-}" ]; then
    file=${file_prefix}.id_${algo}${bits}
  fi

  if [ -e "$file" ]; then
    echo >&2 "ERROR: file already exists: ${file}"
    exit 1
  fi

  ssh-keygen \
    -t "$algo" \
    -b "$bits" \
    -C "$comment" \
    -f "$file" \
    "$@"
}

################################################################################
main "$@"
