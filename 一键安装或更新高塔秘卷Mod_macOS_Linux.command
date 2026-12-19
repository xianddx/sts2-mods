#!/usr/bin/env bash
# ==============================================================================
# 《杀戮尖塔 2 · 高塔秘卷》九部独立资料片 · 一键自动安装与增量更新脚本
# 支持平台：macOS / Linux / SteamOS (Steam Deck) — 零第三方依赖（兼容 macOS 原生 Bash 3.2）
# ==============================================================================
set -euo pipefail

STS2_APP_ID="2868840"
BASELIB_WORKSHOP_ID="3737335127"

REPO_HOME="https://github.com/xianddx/sts2-mods"
DEFAULT_RAW_BASE="${REPO_HOME}/raw/main"

RAW_BASES=()
if [[ -n "${STS2_RAW_BASE:-}" ]]; then
  RAW_BASES+=("${STS2_RAW_BASE%/}")
elif [[ -n "${STS2_PROXY_PREFIX:-}" ]]; then
  RAW_BASES+=("${STS2_PROXY_PREFIX%/}/${DEFAULT_RAW_BASE}")
fi
RAW_BASES+=("${DEFAULT_RAW_BASE}")
PREFERRED_IDX=0

AUTO_YES="${STS2_YES:-0}"
IS_COMMAND_WRAPPER="${STS2_COMMAND_WRAPPER:-1}"
for arg in "$@"; do
  case "$arg" in
    -y|--yes|--auto) AUTO_YES="1" ;;
  esac
done

SCRIPT_DIR=""
if [[ -n "${BASH_SOURCE[0]:-}" && -f "${BASH_SOURCE[0]}" ]]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

OS_KIND="$(uname -s)"

C_CYAN=$'\033[36m'
C_GREEN=$'\033[32m'
C_YELLOW=$'\033[33m'
C_RED=$'\033[31m'
C_GRAY=$'\033[90m'
C_BOLD=$'\033[1m'
C_RESET=$'\033[0m'

pause_if_wrapper() {
  if [[ "$IS_COMMAND_WRAPPER" == "1" && "$AUTO_YES" != "1" && -r /dev/tty ]]; then
    printf "\n按 [回车] 关闭终端窗口..."
    IFS= read -r _ </dev/tty || true
  fi
}

prompt_tty() {
  local prompt_msg="$1"
  local reply=""
  if [[ -r /dev/tty ]]; then
    printf "%s" "$prompt_msg" >/dev/tty
    IFS= read -r reply </dev/tty || true
  else
    printf "%s" "$prompt_msg" >&2
    IFS= read -r reply || true
  fi
  printf "%s" "$reply"
}

compute_sha256() {
  local file="$1"
  if command -v shasum >/dev/null 2>&1; then
    shasum -a 256 "$file" | awk '{print tolower($1)}'
  elif command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$file" | awk '{print tolower($1)}'
  elif command -v openssl >/dev/null 2>&1; then
    openssl dgst -sha256 "$file" | awk '{print tolower($NF)}'
  else
    echo ""
  fi
}

urlencode_filename() {
  local s="$1"
  local LC_ALL=C
  local i ch hex
  local out=""
  for (( i=0; i<${#s}; i++ )); do
    ch="${s:i:1}"
    case "$ch" in
      [a-zA-Z0-9._~-]) out+="$ch" ;;
      *)
        printf -v hex '%%%02X' "'$ch"
        out+="$hex"
        ;;
    esac
  done
  printf "%s" "$out"
}

normalize_mods_dir() {
  local raw="$1"
  raw="${raw#"${raw%%[![:space:]]*}"}"
  raw="${raw%"${raw##*[![:space:]]}"}"
  raw="${raw#\"}" ; raw="${raw%\"}"
  raw="${raw#\'}" ; raw="${raw%\'}"
  [[ -z "$raw" ]] && return 1
  if [[ "$raw" == "~/"* ]]; then
    raw="${HOME}/${raw#~/}"
  fi
  raw="${raw%/}"

  if [[ "$OS_KIND" == "Darwin" ]]; then
    if [[ -d "$raw/SlayTheSpire2.app/Contents/MacOS" ]]; then
      printf "%s" "$raw/SlayTheSpire2.app/Contents/MacOS/mods"
      return 0
    fi
    if [[ "$raw" == *.app && -d "$raw/Contents/MacOS" ]]; then
      printf "%s" "$raw/Contents/MacOS/mods"
      return 0
    fi
    if [[ "$(basename "$raw")" == "MacOS" && -d "$raw" ]]; then
      printf "%s" "$raw/mods"
      return 0
    fi
    if [[ -d "$raw/steamapps/common/Slay the Spire 2/SlayTheSpire2.app/Contents/MacOS" ]]; then
      printf "%s" "$raw/steamapps/common/Slay the Spire 2/SlayTheSpire2.app/Contents/MacOS/mods"
      return 0
    fi
  else
    if [[ -f "$raw/SlayTheSpire2" || -f "$raw/SlayTheSpire2.x86_64" || -f "$raw/SlayTheSpire2.exe" ]]; then
      printf "%s" "$raw/mods"
      return 0
    fi
    if [[ -d "$raw/steamapps/common/Slay the Spire 2" ]]; then
      printf "%s" "$raw/steamapps/common/Slay the Spire 2/mods"
      return 0
    fi
    if [[ "$(basename "$raw")" == "Slay the Spire 2" && -d "$raw" ]]; then
      printf "%s" "$raw/mods"
      return 0
    fi
  fi

  if [[ "$(basename "$raw")" == "mods" ]]; then
    printf "%s" "$raw"
    return 0
  fi
  return 1
}

STEAM_LIBS=()
collect_steam_libs() {
  STEAM_LIBS=()
  local roots=()
  if [[ "$OS_KIND" == "Darwin" ]]; then
    roots+=("$HOME/Library/Application Support/Steam")
  else
    roots+=(
      "$HOME/.local/share/Steam"
      "$HOME/.steam/steam"
      "$HOME/.steam/root"
      "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam"
      "/run/media/mmcblk0p1"
    )
    if [[ -d "/run/media/${USER:-deck}" ]]; then
      local sd
      for sd in "/run/media/${USER:-deck}"/*; do
        [[ -d "$sd" ]] && roots+=("$sd")
      done
    fi
  fi

  local r vdf lp exists
  for r in "${roots[@]}"; do
    [[ -d "$r" ]] || continue
    exists=0
    for lp in "${STEAM_LIBS[@]:-}"; do [[ "$lp" == "$r" ]] && exists=1; done
    [[ "$exists" -eq 0 ]] && STEAM_LIBS+=("$r")

    vdf="$r/steamapps/libraryfolders.vdf"
    if [[ -f "$vdf" ]]; then
      while IFS= read -r lp; do
        [[ -n "$lp" && -d "$lp" ]] || continue
        exists=0
        local item
        for item in "${STEAM_LIBS[@]:-}"; do [[ "$item" == "$lp" ]] && exists=1; done
        [[ "$exists" -eq 0 ]] && STEAM_LIBS+=("$lp")
      done < <(awk -F'"' '/"path"[[:space:]]+"/ { gsub(/\\\\/, "/", $4); print $4 }' "$vdf" 2>/dev/null || true)
    fi
  done
}

detect_mods_dir() {
  if [[ -n "${STS2_MODS_DIR:-}" ]]; then
    if normalize_mods_dir "$STS2_MODS_DIR"; then return 0; fi
    printf "%s" "$STS2_MODS_DIR"
    return 0
  fi

  if [[ -n "$SCRIPT_DIR" ]]; then
    if normalize_mods_dir "$SCRIPT_DIR"; then return 0; fi
    if normalize_mods_dir "$(dirname "$SCRIPT_DIR")"; then return 0; fi
  fi

  local lib acf install_folder game_dir
  for lib in "${STEAM_LIBS[@]:-}"; do
    install_folder="Slay the Spire 2"
    acf="$lib/steamapps/appmanifest_${STS2_APP_ID}.acf"
    if [[ -f "$acf" ]]; then
      local parsed_dir
      parsed_dir="$(awk -F'"' '/"installdir"[[:space:]]+"/ { print $4; exit }' "$acf" 2>/dev/null || true)"
      [[ -n "$parsed_dir" ]] && install_folder="$parsed_dir"
    fi
    if [[ -d "$lib/steamapps/common/$install_folder" ]]; then
      game_dir="$lib/steamapps/common/$install_folder"
    elif [[ -d "$lib/common/$install_folder" ]]; then
      game_dir="$lib/common/$install_folder"
    else
      continue
    fi
    if [[ "$OS_KIND" == "Darwin" ]]; then
      if [[ -d "$game_dir/SlayTheSpire2.app/Contents/MacOS" ]]; then
        printf "%s" "$game_dir/SlayTheSpire2.app/Contents/MacOS/mods"
        return 0
      fi
    else
      printf "%s" "$game_dir/mods"
      return 0
    fi
  done
  return 1
}

choose_mods_dir_interactive() {
  local current_dir="${1:-}"
  if [[ "$OS_KIND" == "Darwin" ]] && command -v osascript >/dev/null 2>&1; then
    printf "\n${C_YELLOW}正在打开 Finder 文件夹选择框（请选择 Slay the Spire 2 游戏目录，或取消后手动粘贴路径）...${C_RESET}\n" >&2
    local picked=""
    picked="$(osascript -e 'try' -e 'POSIX path of (choose folder with prompt "请选择 Slay the Spire 2 游戏文件夹（steamapps/common/Slay the Spire 2）：")' -e 'end try' 2>/dev/null || true)"
    if [[ -n "$picked" ]]; then
      local norm=""
      norm="$(normalize_mods_dir "$picked" || true)"
      if [[ -n "$norm" ]]; then
        printf "%s" "$norm"
        return 0
      fi
      printf "%s" "${picked%/}/mods"
      return 0
    fi
  fi

  local manual
  manual="$(prompt_tty "请粘贴或拖入《杀戮尖塔 2》游戏目录或 mods 目录路径（直接回车取消）: ")"
  if [[ -z "$manual" ]]; then
    printf "%s" "$current_dir"
    return 0
  fi
  local norm_m=""
  norm_m="$(normalize_mods_dir "$manual" || true)"
  if [[ -n "$norm_m" ]]; then
    printf "%s" "$norm_m"
  else
    printf "%s" "${manual%/}/mods"
  fi
}

check_baselib_version() {
  local mods_dir="$1"
  local candidates=()
  [[ -n "$mods_dir" ]] && candidates+=("$mods_dir/BaseLib/BaseLib.json")
  local lib
  for lib in "${STEAM_LIBS[@]:-}"; do
    candidates+=("$lib/steamapps/workshop/content/${STS2_APP_ID}/${BASELIB_WORKSHOP_ID}/BaseLib/BaseLib.json")
    candidates+=("$lib/workshop/content/${STS2_APP_ID}/${BASELIB_WORKSHOP_ID}/BaseLib/BaseLib.json")
  done
  local c ver
  for c in "${candidates[@]:-}"; do
    if [[ -f "$c" ]]; then
      ver="$(awk -F'"' '/"version"[[:space:]]*:/ { print $4; exit }' "$c" 2>/dev/null || true)"
      printf "%s" "${ver:-已安装}"
      return 0
    fi
  done
  return 1
}

check_game_not_running() {
  while pgrep -f "SlayTheSpire2" >/dev/null 2>&1; do
    if [[ "$AUTO_YES" == "1" ]]; then
      printf "\n${C_RED}❌ 检测到《杀戮尖塔 2》正在运行！请先退出游戏后再执行一键安装/更新。${C_RESET}\n" >&2
      exit 1
    fi
    printf "\n${C_YELLOW}⚠️ 检测到《杀戮尖塔 2》正在运行！请先退出游戏以防文件占用。${C_RESET}\n"
    local _
    _="$(prompt_tty "退出游戏后按 [回车] 继续检查...")"
  done
}

fetch_manifest_to() {
  local dest="$1"
  if [[ -n "${STS2_MANIFEST_FILE:-}" && -f "$STS2_MANIFEST_FILE" ]]; then
    cp "$STS2_MANIFEST_FILE" "$dest"
    return 0
  fi

  local total="${#RAW_BASES[@]}"
  local offset idx base url
  local ts
  ts="$(date +%s)"
  for (( offset=0; offset<total; offset++ )); do
    idx=$(( (PREFERRED_IDX + offset) % total ))
    base="${RAW_BASES[$idx]}"
    url="${base}/VERSION_MANIFEST.json?t=${ts}"
    if curl -fsSL --connect-timeout 10 --max-time 25 "$url" -o "$dest" 2>/dev/null; then
      if grep -q '"TenAncientsMod"' "$dest" 2>/dev/null; then
        PREFERRED_IDX="$idx"
        return 0
      fi
    fi
  done

  if [[ -n "$SCRIPT_DIR" && -f "$SCRIPT_DIR/VERSION_MANIFEST.json" ]]; then
    cp "$SCRIPT_DIR/VERSION_MANIFEST.json" "$dest"
    return 0
  fi
  return 1
}

parse_manifest_tsv() {
  local mfile="$1"
  awk '
  BEGIN {
    min_game = "0.115.0"; min_bl = "3.4.9"; cur_mod = "";
    order[1]="TenAncientsMod"; order[2]="SpireOdysseyMod"; order[3]="RepairerMod";
    order[4]="TaxidermistMod"; order[5]="EpigrapherMod"; order[6]="CinderkilnsMod";
    order[7]="PenumbraMod";    order[8]="ApexAbyssMod";    order[9]="AstralLineageMod";
  }
  /"min_game_version"[[:space:]]*:/    { split($0, a, "\""); min_game = a[4] }
  /"min_baselib_version"[[:space:]]*:/ { split($0, a, "\""); min_bl = a[4] }
  /"(TenAncientsMod|SpireOdysseyMod|RepairerMod|TaxidermistMod|EpigrapherMod|CinderkilnsMod|PenumbraMod|ApexAbyssMod|AstralLineageMod)"[[:space:]]*:[[:space:]]*\{/ {
    split($0, a, "\""); cur_mod = a[2]; next
  }
  cur_mod != "" && /"version"[[:space:]]*:/          { split($0, a, "\""); ver[cur_mod] = a[4] }
  cur_mod != "" && /"name_zh"[[:space:]]*:/          { split($0, a, "\""); name_zh[cur_mod] = a[4] }
  cur_mod != "" && /"zip_prefix"[[:space:]]*:/       { split($0, a, "\""); zpref[cur_mod] = a[4] }
  cur_mod != "" && /"zip_file"[[:space:]]*:/         { split($0, a, "\""); zfile[cur_mod] = a[4] }
  cur_mod != "" && /"sha256"[[:space:]]*:/           { split($0, a, "\""); sha[cur_mod] = tolower(a[4]) }
  cur_mod != "" && /"requires_baselib"[[:space:]]*:/ {
    req_bl[cur_mod] = ($0 ~ /false/) ? "0" : "1"
  }
  cur_mod != "" && /"size_bytes"[[:space:]]*:/ {
    line = $0; sub(/.*:[[:space:]]*/, "", line); sub(/[^0-9].*/, "", line); sz[cur_mod] = line
  }
  END {
    printf "META|%s|%s\n", min_game, min_bl
    for (i = 1; i <= 9; i++) {
      m = order[i]
      if (ver[m] != "") {
        zf = (zfile[m] != "") ? zfile[m] : (zpref[m] "_v" ver[m] ".zip")
        rb = (req_bl[m] != "") ? req_bl[m] : "1"
        sb = (sz[m] != "") ? sz[m] : "0"
        printf "MOD|%s|%s|%s|%s|%s|%s|%s\n", m, ver[m], name_zh[m], rb, zf, sb, sha[m]
      }
    }
  }
  ' "$mfile"
}

download_verified_zip() {
  local zname="$1"
  local expected_sha="$2"
  local dest_zip="$3"

  if [[ -n "$SCRIPT_DIR" ]]; then
    local cand
    for cand in "$SCRIPT_DIR/$zname" "$SCRIPT_DIR/releases/$zname"; do
      if [[ -f "$cand" ]]; then
        local lhash
        lhash="$(compute_sha256 "$cand")"
        if [[ -n "$expected_sha" && "$lhash" == "$expected_sha" ]]; then
          printf "  ${C_GREEN}[本地缓存命中] 已复用同目录校验通过的 %s${C_RESET}\n" "$zname"
          cp "$cand" "$dest_zip"
          return 0
        fi
      fi
    done
  fi

  local enc_name
  enc_name="$(urlencode_filename "$zname")"
  local total="${#RAW_BASES[@]}"
  local offset idx base url host_label got_sha

  for (( offset=0; offset<total; offset++ )); do
    idx=$(( (PREFERRED_IDX + offset) % total ))
    base="${RAW_BASES[$idx]}"
    host_label="$(printf "%s" "$base" | awk -F/ '{print $3}')"
    url="${base}/releases/${enc_name}"
    rm -f "$dest_zip"
    printf "  ${C_CYAN}↓ 正在从节点 [%s] 下载 %s ...${C_RESET}\n" "$host_label" "$zname"
    if curl -fL --connect-timeout 15 --speed-time 25 --speed-limit 10240 -# "$url" -o "$dest_zip"; then
      if [[ -n "$expected_sha" ]]; then
        got_sha="$(compute_sha256 "$dest_zip")"
        if [[ -n "$got_sha" && "$got_sha" != "$expected_sha" ]]; then
          printf "  ${C_YELLOW}⚠️ 节点 [%s] 文件 SHA-256 不匹配，正在切换备用源...${C_RESET}\n" "$host_label"
          continue
        fi
      fi
      PREFERRED_IDX="$idx"
      return 0
    else
      printf "  ${C_YELLOW}⚠️ 节点 [%s] 连接超时或中断，正在切换备用源...${C_RESET}\n" "$host_label"
    fi
  done

  return 1
}

open_steam_baselib() {
  local steam_uri="steam://url/CommunityFilePage/${BASELIB_WORKSHOP_ID}"
  if [[ "$OS_KIND" == "Darwin" ]]; then
    open "$steam_uri" >/dev/null 2>&1 || true
  elif command -v xdg-open >/dev/null 2>&1; then
    xdg-open "$steam_uri" >/dev/null 2>&1 || true
  fi
}

main() {
  trap 'pause_if_wrapper' EXIT

  printf "\n${C_CYAN}==========================================================================${C_RESET}\n"
  printf "${C_BOLD}   《杀戮尖塔 2 · 高塔秘卷》九部独立资料片 · 一键自动安装与增量更新工具${C_RESET}\n"
  printf "${C_GRAY}   Codex of the Spire — Auto-Installer & Incremental Updater (%s)${C_RESET}\n" "$OS_KIND"
  printf "${C_CYAN}==========================================================================${C_RESET}\n"

  if ! command -v curl >/dev/null 2>&1 || ! command -v unzip >/dev/null 2>&1; then
    printf "${C_RED}❌ 系统缺少 curl 或 unzip 命令，请先安装后重试。${C_RESET}\n" >&2
    exit 1
  fi

  local tmp_work
  tmp_work="$(mktemp -d "${TMPDIR:-/tmp}/sts2_codex.XXXXXX")"

  printf "${C_GRAY}正在获取《高塔秘卷》云端最新版本清单 (VERSION_MANIFEST.json)...${C_RESET}\n"
  local manifest_file="$tmp_work/VERSION_MANIFEST.json"
  if ! fetch_manifest_to "$manifest_file"; then
    rm -rf "$tmp_work"
    printf "${C_RED}❌ 无法连接至 GitHub 拉取 VERSION_MANIFEST.json，请检查网络（或配置 STS2_PROXY_PREFIX 加速前缀）后重试。${C_RESET}\n" >&2
    exit 1
  fi

  local min_game="0.115.0"
  local min_bl="3.4.9"
  local MOD_IDS=()
  local MOD_VERS=()
  local MOD_NAMES=()
  local MOD_REQBL=()
  local MOD_ZIPS=()
  local MOD_SIZES=()
  local MOD_SHAS=()

  local rec_type f1 f2 f3 f4 f5 f6 f7
  while IFS='|' read -r rec_type f1 f2 f3 f4 f5 f6 f7; do
    if [[ "$rec_type" == "META" ]]; then
      min_game="$f1"
      min_bl="$f2"
    elif [[ "$rec_type" == "MOD" ]]; then
      MOD_IDS+=("$f1")
      MOD_VERS+=("$f2")
      MOD_NAMES+=("$f3")
      MOD_REQBL+=("$f4")
      MOD_ZIPS+=("$f5")
      MOD_SIZES+=("$f6")
      MOD_SHAS+=("$f7")
    fi
  done < <(parse_manifest_tsv "$manifest_file")

  if [[ "${#MOD_IDS[@]}" -eq 0 ]]; then
    rm -rf "$tmp_work"
    printf "${C_RED}❌ 解析 VERSION_MANIFEST.json 失败。${C_RESET}\n" >&2
    exit 1
  fi

  collect_steam_libs
  local mods_dir=""
  mods_dir="$(detect_mods_dir || true)"

  if [[ -z "$mods_dir" ]]; then
    if [[ "$AUTO_YES" == "1" ]]; then
      rm -rf "$tmp_work"
      printf "${C_RED}❌ 未能自动定位《杀戮尖塔 2》目录。请设置 STS2_MODS_DIR='/路径/mods' 或去掉 STS2_YES=1 手动指定目录。${C_RESET}\n" >&2
      exit 1
    fi
    printf "${C_YELLOW}⚠️ 未在默认 Steam 库路径中自动找到《杀戮尖塔 2》。${C_RESET}\n"
    mods_dir="$(choose_mods_dir_interactive "")"
    if [[ -z "$mods_dir" ]]; then
      rm -rf "$tmp_work"
      printf "${C_YELLOW}已取消安装。${C_RESET}\n"
      return 0
    fi
  fi

  while true; do
    local bl_ver=""
    bl_ver="$(check_baselib_version "$mods_dir" || true)"

    printf "\n${C_GREEN}📂 目标安装目录 : %s${C_RESET}\n" "$mods_dir"
    printf "${C_GRAY}🎮 适配游戏版本 : Slay the Spire 2 v%s+${C_RESET}\n" "$min_game"
    if [[ -n "$bl_ver" ]]; then
      printf "${C_GREEN}🧩 前置 BaseLib : 已就绪 (%s)${C_RESET}\n\n" "$bl_ver"
    else
      printf "${C_YELLOW}🧩 前置 BaseLib : 未检测到（除《先古归途》免前置外，其余 8 部需在 Steam 创意工坊订阅 BaseLib >= v%s）${C_RESET}\n\n" "$min_bl"
    fi

    printf "${C_CYAN}序号  资料片                              本地状态            最新版本    体积       依赖${C_RESET}\n"
    printf "${C_GRAY}----  ----------------------------------  ------------------  ----------  ---------  ------------${C_RESET}\n"

    local pending_indices=()
    local count="${#MOD_IDS[@]}"
    local i mid mver mname mreq msize mb_str dep_str jpath local_ver state_txt state_color
    for (( i=0; i<count; i++ )); do
      mid="${MOD_IDS[$i]}"
      mver="${MOD_VERS[$i]}"
      mname="${MOD_NAMES[$i]}"
      mreq="${MOD_REQBL[$i]}"
      msize="${MOD_SIZES[$i]}"
      mb_str="$(awk -v b="$msize" 'BEGIN { printf "%.2f MB", b / 1048576.0 }')"
      if [[ "$mreq" == "0" ]]; then dep_str="免前置原生"; else dep_str="BaseLib>=$min_bl"; fi

      jpath="$mods_dir/$mid/$mid.json"
      if [[ ! -f "$jpath" ]]; then
        state_txt="未安装"
        state_color="$C_GRAY"
        pending_indices+=("$((i + 1))")
      elif [[ ! -f "$mods_dir/$mid/$mid.dll" || ! -f "$mods_dir/$mid/$mid.pck" ]]; then
        state_txt="文件残缺(待修复)"
        state_color="$C_RED"
        pending_indices+=("$((i + 1))")
      else
        local_ver="$(awk -F'"' '/"version"[[:space:]]*:/ { print $4; exit }' "$jpath" 2>/dev/null || true)"
        if [[ "$local_ver" == "$mver" ]]; then
          state_txt="已是最新 v${local_ver}"
          state_color="$C_GREEN"
        else
          state_txt="可更新 v${local_ver:-?}"
          state_color="$C_YELLOW"
          pending_indices+=("$((i + 1))")
        fi
      fi

      printf " [%d]  %-24s\t  %s%-16s%s  v%-9s  %9s  %s\n" \
        "$((i + 1))" "$mname" "$state_color" "$state_txt" "$C_RESET" "$mver" "$mb_str" "$dep_str"
    done

    local target_indices=()
    if [[ "$AUTO_YES" == "1" ]]; then
      if [[ "${#pending_indices[@]}" -eq 0 ]]; then
        rm -rf "$tmp_work"
        printf "\n${C_GREEN}🎉 全部 9 部资料片均已是最新版本，无需重复下载！${C_RESET}\n"
        return 0
      fi
      target_indices=("${pending_indices[@]}")
      printf "\n${C_CYAN}🚀 自动模式：即将一键下载并安装/更新 %d 部资料片...${C_RESET}\n" "${#target_indices[@]}"
    else
      printf "\n"
      if [[ "${#pending_indices[@]}" -gt 0 ]]; then
        printf "${C_GREEN}👉 直接按 [回车] : 一键下载并安装/更新全部 %d 部待装或待更模组（已最新自动跳过）${C_RESET}\n" "${#pending_indices[@]}"
      else
        printf "${C_GREEN}👉 全部 9 部模组均已是最新版！直接按 [回车] 退出，或输入 [F] 强制重装校验${C_RESET}\n"
      fi
      printf "${C_GRAY}   输入序号      : 按需选装/更新指定模组（如 1 3 9 或 1,6,8,9）${C_RESET}\n"
      printf "${C_GRAY}   输入 [F]      : 强制重新下载校验并覆盖全部 9 部模组${C_RESET}\n"
      printf "${C_GRAY}   输入 [P]      : 更改《杀戮尖塔 2》目录      输入 [B] : 唤起 Steam 打开 BaseLib 订阅页${C_RESET}\n"
      printf "${C_GRAY}   输入 [U]      : 卸载指定模组                输入 [Q] : 退出工具${C_RESET}\n\n"

      local choice
      choice="$(prompt_tty "请输入指令并按回车: ")"
      choice="${choice#"${choice%%[![:space:]]*}"}"
      choice="${choice%"${choice##*[![:space:]]}"}"
      local choice_up
      choice_up="$(printf "%s" "$choice" | tr '[:lower:]' '[:upper:]')"

      if [[ -z "$choice_up" ]]; then
        if [[ "${#pending_indices[@]}" -eq 0 ]]; then
          rm -rf "$tmp_work"
          printf "${C_GREEN}全部模组已是最新状态，祝攀塔愉快！${C_RESET}\n"
          return 0
        fi
        target_indices=("${pending_indices[@]}")
      elif [[ "$choice_up" == "Q" ]]; then
        rm -rf "$tmp_work"
        printf "已退出安装工具。\n"
        return 0
      elif [[ "$choice_up" == "P" ]]; then
        local new_dir
        new_dir="$(choose_mods_dir_interactive "$mods_dir")"
        [[ -n "$new_dir" ]] && mods_dir="$new_dir"
        continue
      elif [[ "$choice_up" == "B" ]]; then
        open_steam_baselib
        continue
      elif [[ "$choice_up" == "U" ]]; then
        local u_in
        u_in="$(prompt_tty "请输入要卸载的模组序号（如 2 5，直接回车取消）: ")"
        u_in="$(printf "%s" "$u_in" | tr ',，、;；' '     ')"
        check_game_not_running
        local tok
        for tok in $u_in; do
          if [[ "$tok" =~ ^[1-9]$ ]]; then
            local umid="${MOD_IDS[$((tok - 1))]}"
            local uname="${MOD_NAMES[$((tok - 1))]}"
            if [[ -d "$mods_dir/$umid" ]]; then
              rm -rf "${mods_dir:?}/$umid"
              printf "  ${C_YELLOW}🗑️ 已卸载 %s (%s)${C_RESET}\n" "$uname" "$umid"
            fi
          fi
        done
        continue
      elif [[ "$choice_up" == "F" || "$choice_up" == "A" || "$choice_up" == "ALL" ]]; then
        local k
        for (( k=1; k<=count; k++ )); do target_indices+=("$k"); done
      else
        local clean_sel
        clean_sel="$(printf "%s" "$choice_up" | tr ',，、;；' '     ')"
        local tok
        for tok in $clean_sel; do
          if [[ "$tok" =~ ^([1-9])-([1-9])$ ]]; then
            local s="${BASH_REMATCH[1]}"
            local e="${BASH_REMATCH[2]}"
            local step_k
            for (( step_k=s; step_k<=e; step_k++ )); do target_indices+=("$step_k"); done
          elif [[ "$tok" =~ ^[1-9]$ ]]; then
            target_indices+=("$tok")
          fi
        done
        if [[ "${#target_indices[@]}" -eq 0 ]]; then
          printf "${C_YELLOW}⚠️ 未识别的输入，请直接按回车或输入 1~9 序号。${C_RESET}\n"
          continue
        fi
      fi
    fi

    check_game_not_running
    mkdir -p "$mods_dir"

    local step=0
    local total_sel="${#target_indices[@]}"
    local installed_cnt=0
    local needs_bl=0
    local ti idx0 zname msha zip_tmp ext_tmp f base_f

    for ti in "${target_indices[@]}"; do
      step=$((step + 1))
      idx0=$((ti - 1))
      mid="${MOD_IDS[$idx0]}"
      mver="${MOD_VERS[$idx0]}"
      mname="${MOD_NAMES[$idx0]}"
      zname="${MOD_ZIPS[$idx0]}"
      msha="${MOD_SHAS[$idx0]}"
      [[ "${MOD_REQBL[$idx0]}" == "1" ]] && needs_bl=1

      printf "\n${C_BOLD}[%d/%d] 正在处理《%s》(%s v%s)...${C_RESET}\n" "$step" "$total_sel" "$mname" "$mid" "$mver"
      zip_tmp="$tmp_work/$zname"
      ext_tmp="$tmp_work/extract_$mid"
      rm -rf "$ext_tmp"
      mkdir -p "$ext_tmp"

      if ! download_verified_zip "$zname" "$msha" "$zip_tmp"; then
        rm -rf "$tmp_work"
        printf "${C_RED}❌ 下载《%s》(%s) 失败，请检查网络连接后重试。${C_RESET}\n" "$mname" "$zname" >&2
        exit 1
      fi

      unzip -oq "$zip_tmp" -d "$ext_tmp"
      if [[ ! -f "$ext_tmp/$mid/$mid.dll" ]]; then
        rm -rf "$tmp_work"
        printf "${C_RED}❌ 压缩包 %s 结构异常，未找到 %s/%s.dll。${C_RESET}\n" "$zname" "$mid" "$mid" >&2
        exit 1
      fi

      mkdir -p "$mods_dir/$mid"
      for f in "$ext_tmp/$mid"/*; do
        base_f="$(basename "$f")"
        cp -Rf "$f" "$mods_dir/$mid/$base_f"
      done
      if [[ "$OS_KIND" == "Darwin" ]] && command -v xattr >/dev/null 2>&1; then
        xattr -dr com.apple.quarantine "$mods_dir/$mid" >/dev/null 2>&1 || true
      fi
      rm -f "$zip_tmp"
      rm -rf "$ext_tmp"
      printf "  ${C_GREEN}✅ 已安装/更新至: %s/%s (SHA-256 校验通过)${C_RESET}\n" "$mods_dir" "$mid"
      installed_cnt=$((installed_cnt + 1))
    done

    rm -rf "$tmp_work"

    printf "\n${C_GREEN}==========================================================================${C_RESET}\n"
    printf "${C_GREEN}🎉 大功告成！已成功安装/更新 %d 部资料片至：${C_RESET}\n" "$installed_cnt"
    printf "   %s\n" "$mods_dir"
    printf "${C_GRAY}   （存档、图鉴、时间线进度及自定义 .cfg 配置均已无损保留）${C_RESET}\n"
    printf "${C_GREEN}==========================================================================${C_RESET}\n"

    local bl_after=""
    bl_after="$(check_baselib_version "$mods_dir" || true)"
    if [[ "$needs_bl" -eq 1 && -z "$bl_after" ]]; then
      printf "\n${C_YELLOW}💡 重要提示：当前系统尚未检测到前置依赖 BaseLib (需 v%s+)。${C_RESET}\n" "$min_bl"
      printf "${C_YELLOW}   请在 Steam 创意工坊搜索并订阅 BaseLib（创意工坊编号: %s）。${C_RESET}\n" "$BASELIB_WORKSHOP_ID"
      if [[ "$AUTO_YES" != "1" ]]; then
        local open_ans
        open_ans="$(prompt_tty "是否现在唤起 Steam 客户端打开 BaseLib 订阅页？[Y/n]: ")"
        if [[ -z "$open_ans" || "$open_ans" =~ ^[Yy] ]]; then
          open_steam_baselib
        fi
      fi
    fi
    return 0
  done
}

main "$@"
