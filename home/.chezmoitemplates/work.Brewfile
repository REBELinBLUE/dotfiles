# Additional brewfile only for work Mac

tap 'lucagrulla/tap', trusted: true
tap 'hashicorp/tap', trusted: true

# KubeConfig Manager
brew 'kubecm'
# Docker Credential Helper for Amazon ECR
brew 'docker-credential-helper-ecr'

# Draw UML diagrams
brew 'plantuml'

# Sorting CSV files
brew 'xan'
# Framework for managing multi-language pre-commit hooks
brew 'pre-commit' # FIXME: Might be unused now
# Run local Kubernetes cluster in Docker
brew 'kind' # Used for tests
# Quickly rewrite git repository history
brew 'git-filter-repo' # FIXME: Might be unused now

# HashiCorp Vault CLI tool
brew 'hashicorp/tap/vault', trusted: true

# Jenkins related
# Open-source build automation tool based on the Groovy and Kotlin DSL
brew 'gradle'
# Development kit for the Java programming language
brew 'openjdk@21'

# AWS related
# The best way to tail AWS Cloudwatch Logs from your terminal
brew 'lucagrulla/tap/cw', trusted: true
# CLI tool to build, test, debug, and deploy Serverless applications using AWS SAM
brew 'aws-sam-cli'
# Securely store and access AWS credentials in development environments
brew 'aws-vault'
# Nuke a whole AWS account and delete all its resources
brew 'aws-nuke'

# Feature-rich interactive Jira CLI
brew 'jira-cli'

# Terminal-based AI coding assistant
cask 'claude-code@latest'

#####################
# Mac App Store apps
#####################

mas 'HEIC Converter', id: 1294126402
mas 'InYourFace', id: 1476964367

# Installed automatically but IT not 
# listed brew bundle clean tries to remove it

#############
# Other apps
#############

# Open links in selected browser, profiles, or apps
cask 'yojam'
# Anthropic's official Claude AI desktop app
cask 'claude'
# Java IDE by JetBrains
cask 'intellij-idea'
# Native app email client for Gmail
cask 'mimestream'

# Pkg files which can't be installed as non admin user
# cask 'zoom' 
# cask 'microsoft-teams'

# Not available in casks
# k8sman