#!/usr/bin/env bash
# Enforces the Objective-S naming rules (see Docs/naming.md).
set -euo pipefail

cd "$(dirname "$0")/.."

status=0

# 1. Public ObjC class names must not collide with Apple's OS* symbols.
forbidden='\bOS(Log|LogType|LogMessage|Status|Object|Dictionary|Array|Data|String|Number|Boolean|MetaClass|Atomic|SpinLock)\b'
if matches=$(grep -RInE "$forbidden" Sources/ObjectiveS --include='*.swift' || true); then
    if [ -n "$matches" ]; then
        echo "error: forbidden ObjC class name collides with an Apple OS* symbol:" >&2
        echo "$matches" >&2
        status=1
    fi
fi

# 2. Never declare macro- or C-function-style symbols with the OS_ prefix;
#    Apple reserves the OS_* macro family in <os/base.h>.
if matches=$(grep -RInE '\bOS_[A-Z][A-Za-z0-9_]*' Sources/ObjectiveS --include='*.swift' | grep -vE 'OS_(VERSION|result|option)' || true); then
    if [ -n "$matches" ]; then
        echo "error: OS_* symbols collide with Apple's <os/base.h> macros; use OBJS_* instead:" >&2
        echo "$matches" >&2
        status=1
    fi
fi

# 3. Every public Swift class exposed to Objective-C in Sources must use the OS prefix.
if matches=$(grep -RInE '^(public |open |final |@objc\()?.*\bclass [A-Z][A-Za-z0-9_]*' Sources/ObjectiveS --include='*.swift' \
    | grep -vE 'class (OS|OSRecord)' \
    | grep -vE '^\s*//' || true); then
    if [ -n "$matches" ]; then
        echo "error: Swift class in Sources/ObjectiveS does not use the OS prefix:" >&2
        echo "$matches" >&2
        status=1
    fi
fi

if [ "$status" -eq 0 ]; then
    echo "naming gate: ok"
fi
exit "$status"
