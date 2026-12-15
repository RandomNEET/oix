set shell := ["bash", "-euo", "pipefail", "-c"]

alias os := os-switch
alias ob := os-boot
alias ot := os-test
alias obd := os-build
alias orb := os-rollback
alias or := os-repl

alias hs := home-switch
alias hbd := home-build
alias hr := home-repl

alias uf := update-flake
alias up := update-pkgs

# list recipes
default:
    @just --list --unsorted

# switch nixos
os-switch *args:
    nh os switch {{ args }}

# build nixos for boot
os-boot *args:
    nh os boot {{ args }}

# test nixos
os-test *args:
    nh os test {{ args }}

# build nixos
os-build *args:
    nh os build {{ args }}

# rollback nixos
os-rollback *args:
    nh os rollback {{ args }}

# open nixos repl
os-repl *args:
    nh os repl {{ args }}

# switch home manager
home-switch *args:
    nh home switch {{ args }}

# build home manager
home-build *args:
    nh home build {{ args }}

# open home manager repl
home-repl *args:
    nh home repl {{ args }}

# clean nix store
clean *args:
    nh clean all {{ args }}

# update flake inputs
update-flake *args:
    nix flake update {{ args }}

# update custom packages
update-pkgs *args:
    bash ./pkgs/scripts/update-all.sh {{ args }}

# check flake
check *args:
    nix flake check {{ args }}

# format files
fmt:
    nix fmt

# open nix repl with flake
repl *args:
    nix repl . {{ args }}

# edit secrets
sops host="" user="":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ -n "{{ user }}" ]; then
        if [ -z "{{ host }}" ]; then
            echo "host is required when user is set" >&2
            exit 1
        fi
        dir="hosts/{{ host }}/users/{{ user }}"
        file="$dir/secrets.yaml"
    elif [ -n "{{ host }}" ]; then
        dir="hosts/{{ host }}"
        file="$dir/secrets.yaml"
    else
        file=$(find hosts -type f \( -name 'secrets.yaml' -o -name 'secrets.json' -o -name 'secrets.env' -o -name 'secrets.ini' \) | sort | fzf --prompt='sops> ' || true)
        [ -n "$file" ] || exit 0
        dir=$(dirname "$file")
    fi
    if [ ! -d "$dir" ]; then
        echo "Directory not found: $dir" >&2
        exit 1
    fi
    sops "$file"

# rekey all secrets
sops-rekey:
    #!/usr/bin/env bash
    set -euo pipefail
    while IFS= read -r file; do
        echo "Rekeying: $file"
        sops updatekeys -y "$file"
    done < <(find hosts -type f \( -name 'secrets.yaml' -o -name 'secrets.json' -o -name 'secrets.env' -o -name 'secrets.ini' \) | sort)
