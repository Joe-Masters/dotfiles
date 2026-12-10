#!/bin/sh
# Per-container setup, run by VS Code Dev Containers (dotfiles.installCommand).
# SSH keys come from the host's forwarded ssh-agent; no secrets live here.
set -eu

SKILLS_DIR="${HOME}/notes/skills"
SKILLS_REPO="git@github.com:Joe-Masters/skills.git"
GITHUB_HOST_KEY="github.com ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl"

setup_ssh() {
    mkdir -p "${HOME}/.ssh"
    chmod 700 "${HOME}/.ssh"

    if ! grep -qs '^github.com ssh-ed25519 ' "${HOME}/.ssh/known_hosts"; then
        echo "${GITHUB_HOST_KEY}" >> "${HOME}/.ssh/known_hosts"
        echo "ssh: added GitHub host key"
    fi

    if ! grep -qs '^Host github$' "${HOME}/.ssh/config"; then
        printf '\nHost github\n    HostName github.com\n    User git\n' \
            >> "${HOME}/.ssh/config"
        chmod 600 "${HOME}/.ssh/config"
        echo "ssh: added 'Host github' alias"
    fi
}

setup_skills() {
    if [ -d "${SKILLS_DIR}/.git" ]; then
        git -C "${SKILLS_DIR}" pull --ff-only \
            || echo "skills: pull failed, keeping existing copy"
    else
        mkdir -p "$(dirname "${SKILLS_DIR}")"
        git clone "${SKILLS_REPO}" "${SKILLS_DIR}" \
            || echo "skills: clone failed (is the key in the host ssh-agent?)"
    fi
}

setup_skills_router() {
    src="${HOME}/dotfiles/copilot/skills-router.instructions.md"
    dest="${HOME}/.copilot/copilot-instructions.md"
    mkdir -p "${HOME}/.copilot"
    if [ -e "${dest}" ] && [ ! -L "${dest}" ]; then
        echo "copilot: ${dest} exists and isn't a symlink, leaving it alone"
    else
        ln -sfn "${src}" "${dest}"
    fi
}

setup_ssh
setup_skills
setup_skills_router
