#!/bin/sh
# meanwhile town hook: turns one Claude Code step into one signal for your town.
# Reads the hook's JSON on stdin, decides edit / pass / error / cmd, and posts ONLY that word.
# The command text is read here to tell tests apart and never leaves this machine.
CONF="${MEANWHILE_CONFIG:-$HOME/.config/meanwhile/town}"
[ -r "$CONF" ] || exit 0
KEY=$(sed -n 's/^key=//p' "$CONF" | head -n1)
SERVER=$(sed -n 's/^server=//p' "$CONF" | head -n1)
[ -n "$KEY" ] && [ -n "$SERVER" ] || exit 0

IN=$(cat)
[ -n "$MEANWHILE_DEBUG" ] && printf '%s\n' "$IN" >> "$MEANWHILE_DEBUG"
field() { printf '%s' "$IN" | grep -o "\"$1\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" | head -n1 | sed 's/.*:[[:space:]]*"//; s/"$//'; }
EVENT=$(field hook_event_name)
TOOL=$(field tool_name)

case "$TOOL" in
  Edit|Write|MultiEdit|NotebookEdit)
    [ "$EVENT" = "PostToolUse" ] && KIND=edit || exit 0 ;;
  Bash)
    CMD=$(field command)
    TESTY=no
    printf '%s' "$CMD" | grep -Eqi '(^|[ ;&|/])(pytest|jest|vitest|mocha|phpunit|rspec|ctest|tox|nox)([ ;&|]|$)|(npm|pnpm|yarn|bun|deno)( run)? test|cargo (test|nextest)|go test|mvn( -q)? test|gradlew? test|dotnet test|swift test|mix test|make (test|check)|bundle exec r?spec|python3? -m (pytest|unittest)|rails test' && TESTY=yes
    BUILDY=no
    printf '%s' "$CMD" | grep -Eqi '(^|[ ;&|/])(tsc|eslint|ruff|mypy|make|cargo (build|check|clippy)|go (build|vet)|npm run (build|lint|typecheck))([ ;&|]|$)' && BUILDY=yes
    if [ "$EVENT" = "PostToolUseFailure" ]; then
      if [ "$TESTY" = yes ] || [ "$BUILDY" = yes ]; then KIND=error; else KIND=cmd; fi
    else
      if [ "$TESTY" = yes ]; then
        # a piped test run ("npm test | tail") exits 0 even when tests fail, so read the output for failures
        if printf '%s' "$IN" | grep -Eqi '# fail [1-9]|[^0-9a-z][1-9][0-9]* (failed|failing|errors?)([^a-z]|$)|tests?:[^,]*[1-9][0-9]* failed|FAILED|FAIL:|AssertionError|Traceback \(most recent'; then KIND=error; else KIND=pass; fi
      else KIND=cmd; fi
    fi ;;
  *) exit 0 ;;
esac

# Claude never waits on the town: the signal goes out in the background and its answer is kept in a file.
# The next step reads that file and, if something happened (a building, a monument, a new age, a world
# milestone), shows one line in Claude Code.
STATE="$(dirname "$CONF")"
NOTE="$STATE/note"
if [ -s "$NOTE" ]; then
  MSG=$(head -c 300 "$NOTE" | tr -d '\000-\037"\\'); rm -f "$NOTE"
  [ -n "$MSG" ] && printf '{"systemMessage":"%s"}\n' "$MSG"
fi
( sh "$(dirname "$0")/not.sh" "$SERVER" "$KEY" "$KIND" "$STATE" >/dev/null 2>&1 & ) >/dev/null 2>&1
exit 0
