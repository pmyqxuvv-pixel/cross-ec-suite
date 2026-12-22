#!/usr/bin/env bash
APP_HOME=$(cd -- "$(dirname -- "$0")" && pwd)
APP_NAME=duojia-admin.jar
JAR_PATH=$APP_HOME/$APP_NAME
if [[ ! -f "$JAR_PATH" ]]; then
    JAR_PATH=$APP_HOME/duojia-admin/target/$APP_NAME
fi

find_pid() {
    jps -l | while read -r pid name; do
        if [[ "$name" == "$JAR_PATH" ]]; then
            printf '%s\n' "$pid"
            break
        fi
    done
}

start() {
    if [[ -n "$(find_pid)" ]]; then
        echo "$APP_NAME is running"
        return
    fi
    if [[ ! -f "$JAR_PATH" ]]; then
        echo "Build the application with mvn package first." >&2
        return 1
    fi
    local log_file="$APP_HOME/logs/$APP_NAME.log"
    mkdir -p -- "$APP_HOME/logs" || return 1
    nohup java -Duser.timezone=Asia/Shanghai -Xms512m -Xmx1024m \
        -XX:+HeapDumpOnOutOfMemoryError -jar "$JAR_PATH" "$@" > "$log_file" 2>&1 &
    echo "Started $APP_NAME. Log: $log_file"
}

stop() {
    local pid
    pid=$(find_pid)
    if [[ -z "$pid" ]]; then
        echo "$APP_NAME is stopped"
        return
    fi
    kill -TERM "$pid" || return 1
    for ((attempt = 0; attempt < 30; attempt++)); do
        if [[ "$(find_pid)" != "$pid" ]]; then
            echo "$APP_NAME stopped"
            return
        fi
        sleep 1
    done
    echo "$APP_NAME is still shutting down" >&2
    return 1
}

case "${1:-}" in
    start) shift; start "$@" ;;
    stop) stop ;;
    restart) shift; stop && start "$@" ;;
    status)
        if [[ -n "$(find_pid)" ]]; then
            echo "$APP_NAME is running"
        else
            echo "$APP_NAME is stopped"
        fi
        ;;
    *) echo "Usage: $0 {start|stop|restart|status}" >&2; exit 1 ;;
esac
