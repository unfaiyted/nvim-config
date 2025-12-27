#!/usr/bin/env bash
# Bash Sample - Deployment Script

set -euo pipefail
IFS=$'\n\t'

# Colors for output
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly YELLOW='\033[1;33m'
readonly NC='\033[0m' # No Color

# Configuration
readonly APP_NAME="${APP_NAME:-myapp}"
readonly DEPLOY_DIR="${DEPLOY_DIR:-/opt/apps}"
readonly LOG_FILE="/var/log/${APP_NAME}-deploy.log"
readonly BACKUP_DIR="/var/backups/${APP_NAME}"

# Logging functions
log() {
    local level="$1"
    shift
    local message="$*"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo -e "${timestamp} [${level}] ${message}" | tee -a "$LOG_FILE"
}

info() { log "INFO" "${GREEN}$*${NC}"; }
warn() { log "WARN" "${YELLOW}$*${NC}"; }
error() { log "ERROR" "${RED}$*${NC}"; }

# Error handling
cleanup() {
    local exit_code=$?
    if [[ $exit_code -ne 0 ]]; then
        error "Deployment failed with exit code: $exit_code"
        rollback
    fi
}
trap cleanup EXIT

# Check prerequisites
check_prerequisites() {
    info "Checking prerequisites..."

    local required_commands=("docker" "docker-compose" "curl" "jq")

    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" &>/dev/null; then
            error "Required command not found: $cmd"
            exit 1
        fi
    done

    if [[ ! -d "$DEPLOY_DIR" ]]; then
        warn "Deploy directory does not exist, creating: $DEPLOY_DIR"
        mkdir -p "$DEPLOY_DIR"
    fi

    info "All prerequisites met"
}

# Backup current deployment
backup() {
    info "Creating backup..."

    local backup_file="${BACKUP_DIR}/${APP_NAME}-$(date +%Y%m%d_%H%M%S).tar.gz"
    mkdir -p "$BACKUP_DIR"

    if [[ -d "${DEPLOY_DIR}/${APP_NAME}" ]]; then
        tar -czf "$backup_file" -C "$DEPLOY_DIR" "$APP_NAME"
        info "Backup created: $backup_file"
    else
        warn "No existing deployment to backup"
    fi
}

# Rollback to previous version
rollback() {
    warn "Rolling back to previous version..."

    local latest_backup
    latest_backup=$(find "$BACKUP_DIR" -name "${APP_NAME}-*.tar.gz" | sort -r | head -1)

    if [[ -n "$latest_backup" ]]; then
        rm -rf "${DEPLOY_DIR:?}/${APP_NAME}"
        tar -xzf "$latest_backup" -C "$DEPLOY_DIR"
        info "Rollback completed from: $latest_backup"
    else
        error "No backup found for rollback"
    fi
}

# Deploy application
deploy() {
    local version="${1:-latest}"

    info "Deploying ${APP_NAME} version: ${version}"

    cd "${DEPLOY_DIR}/${APP_NAME}" || exit 1

    # Pull latest images
    docker-compose pull

    # Stop current containers
    docker-compose down --remove-orphans

    # Start new containers
    docker-compose up -d

    # Wait for health check
    local max_attempts=30
    local attempt=0

    while [[ $attempt -lt $max_attempts ]]; do
        if curl -sf "http://localhost:3000/health" &>/dev/null; then
            info "Application is healthy"
            return 0
        fi
        ((attempt++))
        sleep 2
    done

    error "Health check failed after ${max_attempts} attempts"
    return 1
}

# Main function
main() {
    local action="${1:-deploy}"
    local version="${2:-latest}"

    case "$action" in
        deploy)
            check_prerequisites
            backup
            deploy "$version"
            info "Deployment completed successfully"
            ;;
        rollback)
            rollback
            ;;
        backup)
            backup
            ;;
        *)
            error "Unknown action: $action"
            echo "Usage: $0 {deploy|rollback|backup} [version]"
            exit 1
            ;;
    esac
}

main "$@"
