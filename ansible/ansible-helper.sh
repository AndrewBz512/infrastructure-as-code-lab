#!/bin/bash
# Ansible Helper Script

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: $0 [playbook|inventory|docker|health|backup|maintenance] [options]"
    echo ""
    echo "Examples:"
    echo "  $0 playbook site.yml"
    echo "  $0 inventory list"
    echo "  $0 docker status"
    echo "  $0 health check"
    echo "  $0 backup create"
    echo "  $0 maintenance run"
    exit 1
}

if [ $# -lt 1 ]; then
    usage
fi

COMMAND=$1
shift

cd "$SCRIPT_DIR"

case $COMMAND in
    playbook)
        if [ $# -lt 1 ]; then
            echo "Please specify a playbook"
            exit 1
        fi
        ansible-playbook "playbooks/$1" "${@:2}"
        ;;
    inventory)
        case ${1:-list} in
            list)
                ansible-inventory --list
                ;;
            graph)
                ansible-inventory --graph
                ;;
            *)
                echo "Unknown inventory command: $1"
                exit 1
                ;;
        esac
        ;;
    docker)
        ansible-playbook playbooks/site.yml --tags docker
        ;;
    health)
        ansible-playbook playbooks/site.yml --tags health,monitoring
        ;;
    backup)
        ansible-playbook playbooks/site.yml --tags backup
        ;;
    maintenance)
        ansible-playbook playbooks/site.yml --tags maintenance
        ;;
    *)
        usage
        ;;
esac
