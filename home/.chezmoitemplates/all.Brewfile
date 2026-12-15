# Taps

tap 'warrensbox/tap', trusted: true

#tap 'little-angry-clouds/homebrew-my-brews', trusted: true
#tap '1password/tap', trusted: { casks: ['1password-cli@beta'] }
#tap 'derailed/popeye', trusted: true
#tap 'alehouse/homebrew-unofficial'
#tap 'wagoodman/dive', trusted: true
#tap 'derailed/k9s', trusted: true
#tap "alehouse/unofficial", trusted: true
#tap "arttor/tap", trusted: true
#tap 'fairwindsops/tap', trusted: true
#tap "golangci/tap", trusted: true
#tap "thecasualcoder/stable", trusted: true

# Manage your dotfiles across multiple diverse machines, securely
brew "chezmoi"

###########################
# Install standard tools
###########################
# Collection of GNU find, xargs, and locate
brew 'findutils'
# GNU File, Shell, and Text utilities
brew 'coreutils'
# Collection of tools that nobody wrote when UNIX was young
brew 'moreutils'
# C code prettifier
brew 'gnu-indent'
# Command-line option parsing utility
brew 'gnu-getopt'
# GNU version of the tar archiving utility
brew 'gnu-tar'
# GNU implementation of which utility
brew 'gnu-which'
# GNU implementation of the famous stream editor
brew 'gnu-sed'
# Utility for directing compilation
brew 'make'
# Automatic configure script builder
brew 'autoconf'
# Library for command-line editing
brew 'readline'
# GNU Transport Layer Security (TLS) Library
brew 'gnutls'
# Popular GNU data compression program
brew 'gzip'
# GNU awk utility
brew 'gawk'
# OpenBSD freely-licensed SSH connectivity tools
brew 'openssh'
# Utility that provides fast incremental file transfer
brew 'rsync'
# Pager program similar to more
brew 'less'
# Search tool like grep, but optimized for programmers
brew 'ack'
# Extraction utility for .zip compressed archives
brew 'unzip'
# Disk Usage/Free Utility - a better 'df' alternative
brew 'duf'

###################
# Shells & Prompts
###################
# Bourne-Again SHell, a UNIX command interpreter
brew 'bash'
# User-friendly command-line shell for UNIX-like operating systems
brew 'fish'
# UNIX shell (command interpreter)
brew 'zsh'
# Cross-shell prompt for astronauts
brew 'starship'

#######################################################
# More recent/standard versions of some included tools
#######################################################

# GNU grep, egrep and fgrep
brew 'grep'
# Vi 'workalike' with many additional features
brew 'vim'
# File comparison utilities
brew 'diffutils'
# Free (GNU) replacement for the Pico text editor
brew 'nano'
# Interpreted, interactive, object-oriented programming language
brew 'python3'
# Execute binaries from Python packages in isolated environments
brew 'pipx'
# Tool for creating isolated virtual python environments
brew 'virtualenv'

##############
# PHP related
##############
# Switch Apache / Valet / CLI configs between PHP versions
brew 'brew-php-switcher'
# General-purpose scripting language
brew 'php'
# General-purpose scripting language
brew 'php@8.2'
# General-purpose scripting language
brew 'php@8.3'
# General-purpose scripting language
brew 'php@8.4'
# PHP Installer for Extensions
brew 'pie'
# Dependency Manager for PHP
brew 'composer'
# Runtime developer console, interactive debugger and REPL for PHP
brew 'psysh'
#brew 'phpstan'
#brew 'php-cs-fixer'
#brew 'phpunit'
#brew 'php-code-sniffer'

# Needed by dropshare
# Play, record, convert, and stream select audio and video codecs
brew 'ffmpeg'

##############
# Git related
##############
# Distributed revision control system
brew 'git'
# Small git utilities
brew 'git-extras'
# Update multiple git repositories at once
brew 'gitup'
# GitHub command-line tool
brew 'gh'
# Good-lookin' diffs with diff-highlight and more
brew 'diff-so-fancy'

#################
# Docker related
#################
# Container runtimes on MacOS (and Linux) with minimal setup
brew 'colima', restart_service: :always
# Pack, ship and run any application as a lightweight container
brew 'docker'
# Isolated development environments using Docker
brew 'docker-compose'
# Docker CLI plugin for extended build capabilities with BuildKit
brew 'docker-buildx'
# Clean Docker containers, images, networks, and volumes
brew 'docker-clean'
# Platform keystore credential helper for Docker
brew 'docker-credential-helper'
# Smarter Dockerfile linter to validate best practices
brew 'hadolint'
# Top-like interface for container metrics
brew 'ctop'
# Tool for exploring each layer in a docker image
brew 'dive'

#####################
# Kubernetes related
#####################
# Kubernetes command-line interface
brew "kubernetes-cli" # kubectl?
# Tail multiple Kubernetes pods & their containers

brew 'stern'
# Colorize your kubectl output
brew 'kubecolor'
# Kubernetes CLI To Manage Your Clusters In Style!
brew 'k9s'
# A Kubernetes Cluster sanitizer and linter!
brew 'popeye'
# Kubernetes package manager
brew 'helm'
# Kubernetes controller and tool for one-way encrypted Secrets
brew 'kubeseal'
# Process YAML, JSON, XML, CSV and properties documents from the CLI
brew 'yq'
# FAST Kubernetes manifests validator, with support for Custom Resources!
brew 'kubeconform'
# Template-free customization of Kubernetes YAML manifests
brew 'kustomize'
# GitOps Continuous Delivery for Kubernetes
brew 'argocd'
# Package manager for kubectl plugins
brew 'krew'

# Krew plugins
krew 'krew'
krew 'images'
krew 'tree'
krew 'neat'
krew 'ctx'
krew 'ns'

# Official Amazon AWS command-line interface
brew 'awscli'

####################
# Terraform related
####################
# The tfswitch command lets you switch between terraform versions.
cask 'warrensbox/tap/tfswitch', trusted: true
# The tgswitch command lets you switch between terragrunt versions.
brew 'warrensbox/tap/tgswitch', trusted: true
# Static analysis security scanner for your terraform code
brew 'tfsec'
# Vulnerability scanner for container images, file systems, and Git repos
brew 'trivy'
# CLI to print the summary of the terraform plan
brew 'tf-summarize'

# Manage multiple Node.js versions
brew 'nvm' # Instead of node

###################
# Database related
###################
# CLI for MySQL with auto-completion and syntax highlighting
brew 'mycli'
# CLI for Postgres with auto-completion and syntax highlighting
brew 'pgcli'
# Open source relational database management system
brew 'mysql-client@8.4', link: true
# Postgres C API library (includes client)
brew 'libpq@16', link: true
# Command-line interface for SQLite
brew 'sqlite'

###############
# HTTP related
###############
# User-friendly cURL replacement (command-line HTTP client)
brew 'httpie'
# Internet file retriever
brew 'wget'
# Get a file from an HTTP, HTTPS or FTP server
brew 'curl'
# Curl statistics made simple
brew 'httpstat'

###############
# JSON related
###############
# Lightweight and flexible command-line JSON processor
brew 'jq'
# JSON output from a shell
brew 'jo'
# Command-line JSON pretty-printer
brew 'jsonpp'

##############
# Mac related
##############
# Mac App Store command-line interface
brew 'mas'
# Swiss Army Knife for macOS
brew 'm-cli'

##################
# Network related
##################
# Sends magic packets to wake up network-devices
brew 'wakeonlan'
# CLI wrapper for basic network utilities on macOS - ip command
brew 'iproute2mac'

# Other useful commands
# Improved top (interactive process viewer)
brew 'htop'
# Clone of cat(1) with syntax highlighting and Git integration
brew 'bat'
# NCurses Disk Usage
brew 'ncdu'
# Simple, fast and user-friendly alternative to find
brew 'fd'
# Executes a program periodically, showing output fullscreen
brew 'watch'
# Simplistic interactive filtering tool
brew 'peco'
# Shortcut for the 'ps aux | grep' idiom
brew 'psgrep'
# Search tool like grep and The Silver Searcher
brew 'ripgrep' # Used by Todo tree VSCode extension
# Record and share terminal sessions
brew 'asciinema'
# Asciicast to GIF converter
brew 'agg'
# Display directories as trees (with optional color/HTML output)
brew 'tree'
# Monitors sleep, wakeup, and idleness of a Mac
brew 'sleepwatcher', restart_service: :always
# Upgrade all the things
brew 'topgrade'
# Load/unload environment variables based on $PWD
brew 'direnv'
# Command-line interface for Cyberduck (a multi-protocol file transfer tool)
brew 'duck'
# Colorize logfiles and command output
brew 'grc'

####################
# Development tools
####################
# Open source programming language to build simple/reliable/efficient software
brew 'go'
# Safe, concurrent, practical language
brew 'rust'

##########
# Yubikey
##########
# Passphrase entry dialog utilizing the Assuan protocol
brew 'pinentry'
# Tool for managing your YubiKey configuration
brew 'ykman'

##############
# Other tools
##############
# Send macOS User Notifications from the command-line
brew 'terminal-notifier'
# Graph visualization software from AT&T and Bell Labs
brew 'graphviz'
# Static analysis and lint tool, for (ba)sh scripts
brew 'shellcheck'

# Automate deployment, configuration, and upgrading
brew 'ansible'
# Checks ansible playbooks for practices and behaviour
brew 'ansible-lint'

# Batteries-included terminal file manager with rich previews
brew 'elio'
# PDF rendering library (based on the xpdf-3.0 code base)
brew 'poppler'
# SVG rendering tool and library
brew 'resvg'
# 7-Zip is a file archiver with a high compression ratio
brew 'sevenzip' #7zip
# Version control system designed to be a better CVS
brew 'subversion'

# Brings the power of Copilot coding agent directly to your terminal
cask 'copilot-cli'
# Reverse proxy, secure introspectable tunnels to localhost
cask 'ngrok'

# Quicklook
#cask 'qlcolorcode'
#cask 'qlmarkdown'
#cask 'quicklook-json'
#cask 'quicklook-csv'
#cask 'qlstephen'
#cask 'qlprettypatch'
#cask 'qlimagesize'

########
# Fonts
########
# Monospaced Adobe typeface designed for coding
cask 'font-source-code-pro'
# Source Code Pro patched with Nerd Fonts developer icons
cask 'font-sauce-code-pro-nerd-font'
# Adobe sans serif designed for interface text
cask 'font-source-sans-3'
# Transitional serif typeface for Latin, Greek and Cyrillic
cask 'font-source-serif-4'
# Monospaced coding typeface with ligatures for programming operators
cask 'font-fira-code'
# Fira Code patched with Nerd Fonts developer icons
cask 'font-fira-mono-nerd-font'
# Fira Code patched with Nerd Fonts developer icons
cask 'font-fira-code-nerd-font'

# Command-line helper for the 1Password password manager
cask '1password-cli@beta'

#####################
# Mac App Store apps
#####################
mas '1Password for Safari', id: 1569813296
mas 'Fantastical', id: 975937182
mas 'iA Writer', id: 775737590
mas 'SnippetsLab', id: 1006087419
mas 'reMarkable', id: 1276493162
mas 'Unclutter', id: 577085396
mas 'Keynote', id: 361285480
mas 'Numbers', id: 361304891
mas 'Pages', id: 361309726
mas 'Parcel', id: 375589283
mas 'Patterns', id: 429449079
mas 'Pixelmator Pro', id: 1289583905
mas 'Things', id: 904280696
mas 'WireGuard', id: 1451685025

#############
# Other apps
#############
# File and photo tweaking tool
cask 'a-better-finder-attributes'
# Server and cloud storage browser
cask 'cyberduck'
# Automated organisation
cask 'hazel'
# Tool to optimise images to a smaller size
cask 'imageoptim'
# File archiver
cask 'keka'
# Launchpad alternative
cask 'launchos'
# Screenshot measurement and annotation tool
cask 'shottr'
# Open-source code editor
cask 'visual-studio-code'
# Disk space visualiser
cask 'daisydisk'
# Application launcher and productivity software
cask 'alfred'
# All-in-one toolbox for developers
cask 'devutils'
# File sharing solution
cask 'dropshare'
# Terminal emulator as alternative to Apple's Terminal app
cask 'iterm2'
# Native GUI for Homebrew package management
cask 'taphouse'
# Multi-file renaming tool
cask 'name-mangler'
# Utility to move and zoom windows—on one display
cask 'moom'
# Databases and SQL IDE
cask 'datagrip'
# PHP IDE by JetBrains
cask 'phpstorm'
# Verify system files structure, run miscellaneous maintenance and more
cask 'onyx'
# HTTP client that helps testing and describing APIs
cask 'rapidapi'
# Spot and merge differences in text and image files or folders
cask 'kaleidoscope@3'
# HTTP debugging proxy
cask 'proxyman'
# Tool to control external monitor brightness & volume
cask 'monitorcontrol'
# Companion application to MuteMe
cask 'muteme'
# Utility that prevents the system from going to sleep
cask 'domzilla-caffeine'
# Bluesky Social client
cask 'sky'
# Terminal emulator that uses platform-native UI and GPU acceleration
cask 'ghostty'
# PDF reader, editor and annotator
cask 'pdf-expert'
# API documentation browser and code snippet manager
cask 'dash'
# Email client
cask 'fastmail'

# Password manager
# cask '1password', args: { appdir: "/Applications" } # Does not work outside of /Applications

# Pkg files which can't be installed as non admin user
# Optimise your webcam, headset, and Logi Dock for video meetings
# cask 'logitune'
# Tools to protect your files
# cask 'gpg-suite-no-mail'

# VS Code extensions?