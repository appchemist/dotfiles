#!/bin/bash

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 심볼릭 링크 생성 함수
create_symlink() {
    local src="$1"
    local dest="$2"

    if [ -L "$dest" ]; then
        log_warn "$dest 심볼릭 링크가 이미 존재합니다. 덮어씁니다."
        rm "$dest"
    elif [ -f "$dest" ] || [ -d "$dest" ]; then
        log_warn "$dest 파일/디렉토리가 존재합니다. 백업 후 링크를 생성합니다."
        mv "$dest" "${dest}.backup.$(date +%Y%m%d%H%M%S)"
    fi

    ln -s "$src" "$dest"
    log_info "$dest -> $src 링크 생성 완료"
}

# Homebrew 설치 확인
install_homebrew() {
    if ! command -v brew &> /dev/null; then
        log_info "Homebrew 설치 중..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    else
        log_info "Homebrew가 이미 설치되어 있습니다."
    fi
}

# Homebrew 패키지 설치
install_brew_packages() {
    if [ -f "$DOTFILES_DIR/Brewfile" ]; then
        log_info "Brewfile에서 패키지 설치 중..."
        brew bundle --file="$DOTFILES_DIR/Brewfile"
    fi
}

# Oh My Zsh 설치
install_oh_my_zsh() {
    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        log_info "Oh My Zsh 설치 중..."
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    else
        log_info "Oh My Zsh가 이미 설치되어 있습니다."
    fi
}

# Powerlevel10k 테마 설치
install_powerlevel10k() {
    local p10k_dir="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
    if [ ! -d "$p10k_dir" ]; then
        log_info "Powerlevel10k 테마 설치 중..."
        git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$p10k_dir"
    else
        log_info "Powerlevel10k가 이미 설치되어 있습니다."
    fi
}

# TPM (Tmux Plugin Manager) 설치
install_tpm() {
    local tpm_dir="$HOME/.tmux/plugins/tpm"
    if [ ! -d "$tpm_dir" ]; then
        log_info "TPM (Tmux Plugin Manager) 설치 중..."
        git clone https://github.com/tmux-plugins/tpm "$tpm_dir"
    else
        log_info "TPM이 이미 설치되어 있습니다."
    fi
}

# SDKMAN 설치
install_sdkman() {
    if [ ! -d "$HOME/.sdkman" ]; then
        log_info "SDKMAN 설치 중..."
        curl -s "https://get.sdkman.io" | bash
    else
        log_info "SDKMAN이 이미 설치되어 있습니다."
    fi
}

# qmd (로컬 검색 CLI) 설치 — Node 런타임 필요 (Brewfile의 node)
install_qmd() {
    if ! command -v npm &> /dev/null; then
        log_error "npm을 찾을 수 없습니다. Brewfile의 node 설치를 먼저 확인하세요. qmd 설치를 건너뜁니다."
        return 0
    fi

    if ! command -v qmd &> /dev/null; then
        log_info "qmd 설치 중..."
        npm install -g @tobilu/qmd
    else
        log_info "qmd가 이미 설치되어 있습니다."
    fi
}

# Claude Code qmd 플러그인 설치
install_qmd_plugin() {
    if ! command -v claude &> /dev/null; then
        log_error "claude CLI를 찾을 수 없습니다. qmd 플러그인 설치를 건너뜁니다."
        return 0
    fi

    log_info "Claude Code qmd 플러그인 설치 중..."
    claude plugin marketplace add tobi/qmd
    claude plugin install qmd@qmd
}

# 의존성 설치 (Homebrew, Oh My Zsh, Powerlevel10k, SDKMAN, qmd)
install_dependencies() {
    install_homebrew
    install_brew_packages
    install_oh_my_zsh
    install_powerlevel10k
#    install_tpm
    install_sdkman
    install_qmd
    install_qmd_plugin
}

# dotfiles 심볼릭 링크 생성
setup_dotfiles() {
    log_info "Dotfiles 심볼릭 링크 생성 중..."

    create_symlink "$DOTFILES_DIR/zshrc" "$HOME/.zshrc"
    create_symlink "$DOTFILES_DIR/zprofile" "$HOME/.zprofile"
    create_symlink "$DOTFILES_DIR/p10k.zsh" "$HOME/.p10k.zsh"
    create_symlink "$DOTFILES_DIR/gitconfig" "$HOME/.gitconfig"
    create_symlink "$DOTFILES_DIR/gitignore_global" "$HOME/.gitignore_global"
    create_symlink "$DOTFILES_DIR/config" "$HOME/.config"
    create_symlink "$DOTFILES_DIR/claude" "$HOME/.claude"
#    create_symlink "$DOTFILES_DIR/tmux/tmux.conf" "$HOME/.tmux.conf"
    create_symlink "$DOTFILES_DIR/sesh" "$HOME/.config/sesh"
    create_symlink "$DOTFILES_DIR/sdkman/etc" "$HOME/.sdkman/etc"
}

# 홈 디렉토리 구조 생성 (PARA 메소드)
setup_home_directories() {
    local dirs_file="$DOTFILES_DIR/home_directories.txt"
    if [ ! -f "$dirs_file" ]; then
        log_error "home_directories.txt 파일을 찾을 수 없습니다."
        return 1
    fi

    local HOME_DIRECTORIES=()
    while IFS= read -r line || [ -n "$line" ]; do
        [ -z "$line" ] && continue
        HOME_DIRECTORIES+=("$line")
    done < "$dirs_file"

    echo ""
    log_info "홈 디렉토리 구조 설정"
    echo "다음 디렉토리들을 홈 디렉토리에 생성할 수 있습니다:"
    for dir in "${HOME_DIRECTORIES[@]}"; do
        echo "  - $dir"
    done
    echo ""

    printf "디렉토리를 생성하시겠습니까? [y/N]: "
    read -r response

    if [[ "$response" =~ ^[Yy]$ ]]; then
        for dir in "${HOME_DIRECTORIES[@]}"; do
            local target_dir="$HOME/$dir"
            if [ -d "$target_dir" ]; then
                log_info "$dir 디렉토리가 이미 존재합니다."
            else
                mkdir -p "$target_dir"
                log_info "$dir 디렉토리 생성 완료"
            fi
        done
    else
        log_info "디렉토리 생성을 건너뜁니다."
    fi
}

# 메인 실행
main() {
    log_info "dotfiles 설치를 시작합니다..."

    setup_dotfiles
    install_dependencies
    setup_home_directories

    log_info "설치가 완료되었습니다!"
    log_info "터미널을 재시작하거나 'source ~/.zshrc'를 실행하세요."
}

# 옵션 처리
case "${1:-}" in
    --link-only)
        setup_dotfiles
        ;;
    --deps-only)
        install_dependencies
        ;;
    --dirs-only)
        setup_home_directories
        ;;
    --help)
        echo "Usage: $0 [OPTION]"
        echo ""
        echo "Options:"
        echo "  (no option)   전체 설치 실행"
        echo "  --link-only   dotfiles 심볼릭 링크만 생성"
        echo "  --deps-only   의존성만 설치 (Homebrew, Oh My Zsh, Powerlevel10k, SDKMAN, qmd)"
        echo "  --dirs-only   홈 디렉토리 구조만 생성"
        echo "  --help        도움말 출력"
        ;;
    *)
        main
        ;;
esac
