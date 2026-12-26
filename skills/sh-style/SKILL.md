---
name: sh-style
description: >
    When: Writing or editing a POSIX `sh` script, or porting a tool to `sh`.
    Activation auto: load and apply the skill automatically whenever the skill's
    When condition matches. Purpose: Portable POSIX `sh` scripting style with
    4-space layout and `sed`-based text handling. Covers portable POSIX `sh`
    style—including tool choice, quoting, 4-space layout, line continuation,
    comments, naming, error output, and `tput` colours
metadata:
    id: 36658fff-7e55-423b-b3c7-f864d1d42402
    source: https://github.com/rzjnzk/skills
    author: Robert Zack Jaidyn Norris-Karr
    author-url: https://github.com/rzjnzk
    copyright: Copyright (c) 2026 Robert Zack Jaidyn Norris-Karr
    route: authoring-and-style
    route-order: 2
    purpose: >-
        Portable POSIX `sh` scripting style with 4-space layout and `sed`-based text
        handling. Covers portable POSIX `sh` style—including tool choice, quoting,
        4-space layout, line continuation, comments, naming, error output, and
        `tput` colours
    trigger: >-
        Writing or editing a POSIX `sh` script, or porting a tool to `sh`
    activation: auto
---

# Portable POSIX `sh` style

`metadata.id`: `36658fff-7e55-423b-b3c7-f864d1d42402`

Resolve referenced skills locally first—checking installed skills, then sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded `metadata.id` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference.

Write portable POSIX `sh` that runs cleanly on restricted systems—such as embedded devices and BusyBox—as well as on full Linux and macOS. Match this style when writing a new script or editing an existing one.

Use skill:

```yaml
skill: writing-style
metadata.id: d0f2f2ee-bfb6-46b7-8d0e-91703067dbff
fallback: https://raw.githubusercontent.com/rzjnzk/skills/master/skills/writing-style/SKILL.md
context: |
    Apply to all English comments and documentation written in or alongside the shell script.
```

## Portability

- Use `#!/bin/sh` and POSIX `sh` only: no `local`, arrays, `[[ ]]`, `function`, `source`, `$RANDOM`, `echo -e`, process substitution, or `<<<`.
- Use `sed` for all text work. Never use `awk` or `grep`. Avoid `tr`, `cut`, `readlink`, `realpath`, `mktemp`, and `jq` too, since they are missing or differ on small systems. Prefer `sed -n "1p"` over `head -n 1` to avoid an extra dependency.
- Keep `sed` to POSIX: no `-i`, `-E`, or `-r`; no `\n` or `\t` in a replacement; no `\|`, `\+`, or `\?`. Put a newline into a replacement as a backslash and a real newline, and obtain a tab or carriage return from `printf`:

    ```sh
    _tab="$(printf "\t")"
    _cr="$(printf "\r")"
    ```

- Check that a command exists with `command -v NAME > /dev/null 2>&1`, never `which`.
- Prefer a fallback chain to a hard dependency, such as trying `curl` then `wget`.
- Run every script through `sh -n`, `dash -n`, and `shellcheck -s sh` when they exist, and through `busybox sh` when it exists.

## Quoting and expansion

- Always brace variables, and always quote them: `"${var}"`, `"${1}"`, `"${@}"`, `"${?}"`.
- Prefer double quotes everywhere, including around `sed` scripts, and escape what the shell would otherwise expand:

    ```sh
    sed -n "s/.*\"sha\"[ ]*:[ ]*\"\([0-9a-f]*\)\".*/\1/p"
    ```

- Use single quotes only when a string must not be expanded at all.
- Write code names in messages with escaped backticks: `` "Failed to source \`${1}\`." ``.

## Layout

- Indent with 4 spaces. Leave a blank line between logical steps, and before `exit`, `return`, `break`, and `continue` when they follow other commands.
- Put `if`, `elif`, `while`, and `then` or `do` on their own lines, with the condition indented below:

    ```sh
    if
        ! test -d "${HOME}"
    then
        printf "%s\n" "${_t_f_red}Error:${_t_reset} The \`HOME\` environment variable is not a valid path." 1>&2

        exit 1
    fi
    ```

- Write an endless loop as `while`, then `:` on its own line, then `do`.
- Break `for` after the keyword with a backslash:

    ```sh
    for \
        _path in "${HOME}/bin/"*
    do
        ...
    done
    ```

- Use `test`, never `[ ]`. Use `if` and `elif` chains of `test "${1}" = "value"`, not `case`.
- Define functions as `_name()` with the opening brace on the next line. When a function needs no globals of its own, wrap its body in `( )` so its variables stay local; otherwise give each variable a prefix unique to the function or module.
- Redirect into a loop after a continued `done`:

    ```sh
    done \
    < "${U_DIR}/config/profile/.conf"
    ```

## Line continuation

- End the line with ` \` and start the next line with the operator, at the same indent as the command it continues: `&&`, `||`, or `|`.

    ```sh
    if
        test "${#}" -eq 0 \
        || test "${1}" = "help"
    then
    ```

    ```sh
    curl -sS "https://example.invalid/script.sh" \
    | _var="${_var}" sh -s -- "${@}"
    ```

- Put the arguments of a multi-line `printf` one per line, indented 4 more spaces, with any redirection after the last one:

    ```sh
    printf "%s\n" \
        "${_t_f_red}Error:${_t_reset} Failed to delete the temporary directory: \`${_tmpdir}\`." \
        "${_indent}Please delete the directory manually: \`rm -rf \"${_tmpdir}\"\`" 1>&2
    ```

- Write a long `sed` script as a double-quoted block on its own lines, one command per line ending in `;`, with a continued address before a `{` block:

    ```sh
    sed -n \
        "
            /^# NAME *$/ \
            {
                n;
                s/^.* - //p;
            }
        " \
        "${1}"
    ```

## Names

- Prefix every variable and function with `_`, and use `snake_case`: `_tmpdir`, `_file_name`, `_print_help`.
- Separate a namespace from a name with `__`: `_repository_base__url`, `_lib__print_err`, `_lib_terminal_text_attributes__colors`. A library function is `_lib__NAME`.
- Name booleans `_is_NAME`, with the string values `"true"` and `"false"`, compared with `test "${_is_x}" = "true"`.
- Quote every assigned value, even numbers: `_i="0"`.

## Output and errors

- Print with `printf "%s\n" "text"`, never `echo`.
- Send errors to `stderr` with `1>&2`, starting with a red `Error:`, and indent any follow-up lines with `${_indent}`, which is 4 spaces. Use a blue `Hint:` for advice.
- Silence a probe with `> /dev/null 2>&1`, with spaces around `>`.
- Start scripts with `set -e`, and clean up in an `_on_exit` function that saves `"$?"` first:

    ```sh
    _on_exit()
    {
        _exit_code="$?"

        rm -rf "${_tmpdir}"

        exit "${_exit_code}"
    }

    trap _on_exit EXIT INT TERM HUP
    ```

- Make a temporary directory with a `mkdir` loop on `/tmp/NAME.$$.N`, not `mktemp`.
- Read lines with `IFS="" read -r _line`.
- Source files with `\. "${path}"`, the backslash stopping an alias called `.` from being used.
- Use `--` before path arguments: `mkdir -p -- "${dir}"`, `basename -- "${0}"`, `dirname -- "${0}"`.
- Find the script's own folder with `"$(cd -- "$(dirname -- "${0}")" && pwd)"`.

## Colours

Store `tput` output in variables once, at the top, with errors silenced, then embed the variables in strings. Never write raw ANSI escapes.

```sh
_t_reset="$(tput sgr0 2> /dev/null || :)"
_t_f_red="$(tput setaf 1 2> /dev/null || :)"
_t_f_green="$(tput setaf 2 2> /dev/null || :)"
_t_f_yellow="$(tput setaf 3 2> /dev/null || :)"
_t_f_blue="$(tput setaf 4 2> /dev/null || :)"
_t_f_cyan="$(tput setaf 6 2> /dev/null || :)"
_t_dim="$(tput dim 2> /dev/null || :)"

printf "%s\n" "${_t_f_red}Error:${_t_reset} Neither \`curl\` nor \`wget\` is available." 1>&2
```

`_t_f_` is a foreground colour, and `_t_` alone is an attribute. Longer names such as `_lib_terminal_text_attributes__fg_red` are the library form of the same convention.

## Comments

- Begin a script with a man-page-style header from line 2, with indented sections: `NAME`, as `name - description`; `SYNOPSIS`; `DESCRIPTION`; `OPTIONS`; `DEPENDENCIES`, a list starting with `- POSIX-compliant shell.`; `AUTHORS`; and `NOTES`. `--help` prints this header with `sed`, from line 3 to the first blank line.
- Write comments as full sentences ending in a full stop, above the code they describe, with code names in backticks.
- Use the tags `# TODO: `, `# INFO: `, and `# shellcheck disable=SCxxxx`, the last directly above the line it covers.
- Mark sections with matching `# BEGIN Description.` and `# END Description.` lines.

## Robustness additions

Apply these safeguards for scripts that must not fail on small systems:

- Under `set -e`, a failing command substitution in an assignment ends the script, so add `|| :` where failure is acceptable: `_t_reset="$(tput sgr0 2> /dev/null || :)"` keeps the script running with no `tput` or no `TERM`.
- Prefer `$(( ))` over `expr` for arithmetic: `expr` exits 1 when the result is 0, which ends a `set -e` script, and spawns a process on each call. Keep to whole numbers, such as milliseconds rather than fractions of a second, and add a `1` prefix to stop a leading zero from being parsed as octal: `$((1${_minutes} - 100))`.
- When a script must find its real folder through symlinks, follow each link with `ls -ld` and `sed "s/^.* -> //"`, since `readlink -f` is not POSIX. When `$0` is not a file—because the script was sourced or piped into `sh`—stop with a clear error using `return 1 2> /dev/null || exit 1` before `set -e`.
- Build up optional command arguments in `"${@}"` with `set --`, since POSIX `sh` has no arrays.
