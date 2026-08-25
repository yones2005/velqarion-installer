#!/usr/bin/env bash
set -Eeuo pipefail
umask 077

readonly PRIVATE_REPOSITORY="yones2005/velqarion-bot"
readonly PRIVATE_BRANCH="main"
readonly INSTALL_DIR="/opt/velqarion-bot-installer"

MODE="install"
if [[ "${1:-}" == "--verify-only" ]]; then
    MODE="verify"
elif [[ -n "${1:-}" ]]; then
    echo "Usage: bash $0 [--verify-only]" >&2
    exit 2
fi

fail() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ ${EUID:-$(id -u)} -eq 0 ]] || fail 'این نصب‌کننده باید با دسترسی root اجرا شود.'
[[ -r /etc/os-release ]] || fail 'سیستم‌عامل قابل شناسایی نیست.'

# shellcheck disable=SC1091
source /etc/os-release
[[ "${ID:-}" == ubuntu && "${VERSION_ID:-}" == 22.04 ]] || fail 'فقط Ubuntu 22.04 پشتیبانی می‌شود.'
[[ -r /dev/tty && -w /dev/tty ]] || fail 'این نصب‌کننده باید در ترمینال تعاملی اجرا شود.'
if [[ "$MODE" == "install" ]]; then
    [[ ! -f /etc/velqarion/finalized-at ]] || fail 'این نصب قبلاً نهایی شده است و نباید دوباره اجرا شود.'
    if [[ -e "$INSTALL_DIR" ]]; then
        SOURCE_MARKER="$INSTALL_DIR/.velqarion-source-commit"
        [[ -f "$SOURCE_MARKER" ]] || fail "مسیر $INSTALL_DIR وجود دارد اما نشان تأیید منبع ندارد؛ ادامه خودکار متوقف شد."
        INSTALLED_COMMIT="$(tr -d '\r\n' <"$SOURCE_MARKER")"
        [[ "$INSTALLED_COMMIT" =~ ^[0-9a-f]{40}$ ]] || fail 'نشان نسخه نصب نیمه‌تمام معتبر نیست.'
        [[ -d "$INSTALL_DIR/apps/max" && -f "$INSTALL_DIR/install.sh" ]] || fail 'فایل‌های نصب نیمه‌تمام ناقص‌اند.'
        bash -n "$INSTALL_DIR/install.sh"
        bash -n "$INSTALL_DIR/scripts/finalize.sh"
        echo "ادامه نصب تأییدشده از نسخه $INSTALLED_COMMIT" >/dev/tty
        exec bash "$INSTALL_DIR/install.sh" </dev/tty
    fi
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq ca-certificates curl jq tar >/dev/null

WORK_DIR="$(mktemp -d /tmp/velqarion-public-installer.XXXXXX)"
AUTH_CONFIG="$WORK_DIR/github-auth.conf"
COMMIT_JSON="$WORK_DIR/commit.json"
ARCHIVE="$WORK_DIR/project.tar.gz"
SOURCE_DIR="$WORK_DIR/project"

cleanup() {
    if [[ -f "$AUTH_CONFIG" ]]; then
        chmod 600 "$AUTH_CONFIG" 2>/dev/null || true
        dd if=/dev/zero of="$AUTH_CONFIG" bs=1 count="$(wc -c <"$AUTH_CONFIG")" conv=notrunc status=none 2>/dev/null || true
    fi
    unset GITHUB_TOKEN
    chmod -R u+rwX "$WORK_DIR" 2>/dev/null || true
    rm -rf -- "$WORK_DIR"
}
trap cleanup EXIT INT TERM

echo 'یک GitHub Fine-grained Token فقط‌خواندنی برای مخزن velqarion-bot وارد کنید.' >/dev/tty
read -r -s -p 'GitHub read-only token: ' GITHUB_TOKEN </dev/tty
printf '\n' >/dev/tty
[[ -n "$GITHUB_TOKEN" ]] || fail 'توکن GitHub خالی است.'

{
    printf 'header = "Authorization: Bearer %s"\n' "$GITHUB_TOKEN"
    printf 'header = "Accept: application/vnd.github+json"\n'
    printf 'header = "X-GitHub-Api-Version: 2022-11-28"\n'
} >"$AUTH_CONFIG"
chmod 600 "$AUTH_CONFIG"

curl --fail --location --silent --show-error \
    --config "$AUTH_CONFIG" \
    --output "$COMMIT_JSON" \
    "https://api.github.com/repos/$PRIVATE_REPOSITORY/commits/$PRIVATE_BRANCH"

EXPECTED_COMMIT="$(jq -er '.sha | select(test("^[0-9a-f]{40}$"))' "$COMMIT_JSON")" \
    || fail 'نسخه مخزن خصوصی از GitHub تأیید نشد.'

curl --fail --location --silent --show-error \
    --config "$AUTH_CONFIG" \
    --output "$ARCHIVE" \
    "https://api.github.com/repos/$PRIVATE_REPOSITORY/tarball/$EXPECTED_COMMIT"

dd if=/dev/zero of="$AUTH_CONFIG" bs=1 count="$(wc -c <"$AUTH_CONFIG")" conv=notrunc status=none 2>/dev/null || true
rm -f -- "$AUTH_CONFIG"
unset GITHUB_TOKEN

tar -tzf "$ARCHIVE" >/dev/null || fail 'فایل دریافتی پروژه سالم نیست.'
mkdir -p "$SOURCE_DIR"
tar -xzf "$ARCHIVE" --strip-components=1 -C "$SOURCE_DIR"
[[ -d "$SOURCE_DIR/apps/max" && -f "$SOURCE_DIR/install.sh" ]] || fail 'ساختار پروژه ناقص است.'
bash -n "$SOURCE_DIR/install.sh"
bash -n "$SOURCE_DIR/scripts/finalize.sh"

if [[ "$MODE" == "verify" ]]; then
    echo "VELQARION_PUBLIC_INSTALLER_VERIFY_OK $EXPECTED_COMMIT" >/dev/tty
    exit 0
fi

printf '%s\n' "$EXPECTED_COMMIT" >"$SOURCE_DIR/.velqarion-source-commit"
chmod 600 "$SOURCE_DIR/.velqarion-source-commit"
mkdir -p "$(dirname "$INSTALL_DIR")"
mv -- "$SOURCE_DIR" "$INSTALL_DIR"
chmod 700 "$INSTALL_DIR/install.sh"

echo "نسخه خصوصی تأیید شد: $EXPECTED_COMMIT" >/dev/tty
trap - EXIT INT TERM
cleanup
exec bash "$INSTALL_DIR/install.sh" </dev/tty
