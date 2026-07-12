#!/usr/bin/env bash
set -euo pipefail

BANNER_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BANNER_ROOT_DIR="$(cd "$BANNER_SCRIPT_DIR/../.." && pwd)"

render_with_kitty_icat() {
  local asset="$1"
  local place
  place="${CHIKOO_KITTY_PLACE:-28x10@0x0}"

  if ! command -v kitten >/dev/null 2>&1; then
    return 1
  fi

  # Render compact image in terminal cell coordinates.
  kitten icat --stdin=no --place "$place" "$asset" >/dev/null 2>&1 || return 1
  printf '\n'
  return 0
}

print_banner() {
  local allow_color
  allow_color=1
  if [ "${CHIKOO_BANNER_COLOR:-1}" = "0" ]; then
    allow_color=0
  elif [ -n "${NO_COLOR:-}" ] && [ "${CHIKOO_BANNER_RESPECT_NO_COLOR:-0}" = "1" ]; then
    allow_color=0
  fi

  local asset custom_image
  custom_image="${CHIKOO_BANNER_IMAGE:-}"
  if [ -n "$custom_image" ] && [ -f "$custom_image" ]; then
    asset="$custom_image"
  elif [ -f "$BANNER_ROOT_DIR/assets/sapodilla-logo.png" ]; then
    asset="$BANNER_ROOT_DIR/assets/sapodilla-logo.png"
  elif [ -f "$BANNER_ROOT_DIR/assets/sapodilla.png" ]; then
    asset="$BANNER_ROOT_DIR/assets/sapodilla.png"
  else
    asset="$BANNER_ROOT_DIR/assets/sapodilla.ppm"
  fi

  if [ "$allow_color" -eq 1 ] && [ -f "$asset" ]; then
    # Prefer Kitty graphics protocol when running in Kitty.
    if [ -n "${KITTY_WINDOW_ID:-}" ] || [[ "${TERM:-}" == *kitty* ]] || [ "${CHIKOO_BANNER_BACKEND:-}" = "kitty" ]; then
      if render_with_kitty_icat "$asset"; then
        if command -v figlet >/dev/null 2>&1; then
          figlet -f small "chikoo-skills"
        else
          echo "chikoo-skills"
        fi
        return 0
      fi
    fi

    # Fallback for non-Kitty terminals.
    if command -v chafa >/dev/null 2>&1; then
      local banner_size banner_symbols banner_dither
      banner_size="${CHIKOO_BANNER_SIZE:-44x22}"
      banner_symbols="${CHIKOO_BANNER_SYMBOLS:-block+space}"
      banner_dither="${CHIKOO_BANNER_DITHER:-ordered}"

      chafa --size="$banner_size" --symbols "$banner_symbols" --dither "$banner_dither" --color-space rgb "$asset"
      if command -v figlet >/dev/null 2>&1; then
        figlet -f small "chikoo-skills"
      else
        echo "chikoo-skills"
      fi
      return 0
    fi
  fi

  if [ "$allow_color" -eq 1 ]; then
    # Smooth sapodilla render: rounded glyphs + subtle shading
    local c_reset c_stem c_f1 c_f2 c_f3 c_f4 c_label
    c_reset='\033[0m'
    c_stem='\033[38;5;34m'
    c_f1='\033[38;5;95m'
    c_f2='\033[38;5;131m'
    c_f3='\033[38;5;137m'
    c_f4='\033[38;5;180m'
    c_label='\033[35m'

    printf '%b\n' "        ${c_stem}◜◝${c_reset}"
    printf '%b\n' "      ${c_stem}◜◉◉◝${c_reset}"
    printf '%b\n' "    ${c_f1}◜◉◉◉◉◉◝${c_reset}"
    printf '%b\n' "   ${c_f2}◜◉◉◉◉◉◉◉◝${c_reset}"
    printf '%b\n' "   ${c_f3}◟◉◉◉◉◉◉◉◞${c_reset}"
    printf '%b\n' "    ${c_f4}◟◉◉◉◉◉◞${c_reset}"
    printf '%b\n' "      ${c_f3}◟◉◉◉◞${c_reset}"

    if command -v figlet >/dev/null 2>&1; then
      while IFS= read -r line; do
        printf '%b\n' "${c_label}${line}${c_reset}"
      done < <(figlet -f small "chikoo-skills")
    else
      printf '%b\n' "   ${c_label}chikoo-skills${c_reset}"
    fi
  else
    cat <<'EOF'
        /\
      /oooo\
    /oooooooo\
   /oooooooooo\
   \oooooooooo/
    \oooooooo/
      \oooo/
   chikoo-skills
EOF
  fi
}
