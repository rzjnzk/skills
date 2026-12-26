#!/bin/sh
#
# NAME
#     test-skills.sh - POSIX validation suite for the skills repository
#
# SYNOPSIS
#     .github/scripts/test-skills.sh [--no-color]
#     sh .github/scripts/test-skills.sh [--no-color]
#
# DESCRIPTION
#     Validates every original and third-party skill under `skills/`, checks
#     YAML frontmatter portability and 4-space indentation, verifies unique
#     canonical UUIDv4 identifiers and cross-file name consistency, enforces
#     1-to-1 sync across `AGENTS.md`, `.agents/routes/*.md`, `skills/`, and
#     `README.md`, checks copyright years on modified repository-owned skills,
#     runs a dry-run test of `.github/workflows/init-template.yml`, and
#     syntax-checks bundled `.sh` and `.py` scripts.
#
# OPTIONS
#     --no-color
#         Disable `tput` colour output.
#     -h, --help
#         Print this help text and exit.
#
# DEPENDENCIES
#     - POSIX-compliant shell.
#     - `sed`, `find`, `sort`, `git`, `wc`, `cp`, `rm`, `mkdir`, `cmp`, `date`.
#     - Optional `tput` for coloured status output.
#     - Optional `shellcheck` for static shell checks on bundled `.sh` scripts.
#     - Optional `python3` for template-workflow dry-run execution and `.py`
#       syntax checks.
#
# AUTHORS
#     Robert Zack Jaidyn Norris-Karr <https://github.com/rzjnzk>
#
# NOTES
#     Written in portable POSIX `sh` using `sed` and `test` string comparisons.

if
    ! test -f "${0}"
then
    printf "%s\n" "Error: Execute \`test-skills.sh\` as a file rather than sourcing or piping it." 1>&2

    # shellcheck disable=SC2317
    return 1 2> /dev/null || exit 1
fi

set -e

# BEGIN Terminal colours, constants, and cleanup trap.

_is_color="true"

while
    test "${#}" -gt 0
do
    if
        test "${1}" = "-h" \
        || test "${1}" = "--help"
    then
        sed -n \
            "
                3,/^$/ \
                {
                    /^$/d;
                    s/^# //;
                    s/^#$//;
                    p;
                }
            " \
            -- "${0}"

        exit 0
    elif
        test "${1}" = "--no-color"
    then
        _is_color="false"
    else
        printf "%s\n" "Error: Unknown option \`${1}\`." 1>&2

        exit 1
    fi

    shift
done

_t_reset=""
_t_f_red=""
_t_f_green=""
_t_f_yellow=""

if
    test "${_is_color}" = "true" \
    && test -t 1
then
    _t_reset="$(tput sgr0 2> /dev/null || :)"
    _t_f_red="$(tput setaf 1 2> /dev/null || :)"
    _t_f_green="$(tput setaf 2 2> /dev/null || :)"
    _t_f_yellow="$(tput setaf 3 2> /dev/null || :)"
fi

_indent="    "
_tab="$(printf "\t")"
_en_dash="$(printf "\342\200\223")"
_em_dash="$(printf "\342\200\224")"
_placeholder_uuid="00000000-0000-4000-8000-000000000000"
_expected_meta_order="id source author author-url copyright"
_expected_routing_meta="route route-order purpose trigger activation"
_expected_route_hdr="skill_name|metadata.id|relative_path|purpose|trigger_condition|activation"
_resolution_rule="Resolve referenced skills locally first${_em_dash}checking installed skills, then sibling \`skills/<name>/SKILL.md\`${_em_dash}and confirm \`metadata.id\` matches; fetch the fallback URL only if missing locally or the ID mismatches. Track loaded \`metadata.id\` values in context and never re-read an already loaded skill; simply note and apply it at each subsequent reference."
_uuid_bre="[0-9A-Fa-f]\{8\}-[0-9A-Fa-f]\{4\}-4[0-9A-Fa-f]\{3\}-[89abAB][0-9A-Fa-f]\{3\}-[0-9A-Fa-f]\{12\}"

_tmpdir=""

_on_exit()
{
    _exit_code="$?"

    if
        test -n "${_tmpdir}" \
        && test -d "${_tmpdir}"
    then
        rm -rf -- "${_tmpdir}"
    fi

    exit "${_exit_code}"
}

trap _on_exit EXIT INT TERM HUP

_mk_tmpdir()
(
    _n="0"

    while
        :
    do
        _cand="/tmp/test_skills.$$.${_n}"

        if
            mkdir -- "${_cand}" 2> /dev/null
        then
            printf "%s\n" "${_cand}"

            exit 0
        fi

        _n="$((_n + 1))"

        if
            test "${_n}" -gt 1000
        then
            printf "%s\n" "Error: Failed to create temporary directory under \`/tmp\`." 1>&2

            exit 1
        fi
    done
)

_resolve_self_dir()
(
    _target="${1}"
    _hops="0"

    while
        test -L "${_target}"
    do
        _hops="$((_hops + 1))"

        if
            test "${_hops}" -gt 40
        then
            printf "%s\n" "Error: Too many symbolic link levels resolving \`${1}\`." 1>&2

            exit 1
        fi

        _dir="$(cd -- "$(dirname -- "${_target}")" && pwd)"
        # shellcheck disable=SC2012
        _dest="$(ls -ld -- "${_target}" | sed "s/^.* -> //")"

        if
            test "${_dest#/}" = "${_dest}"
        then
            _target="${_dir}/${_dest}"
        else
            _target="${_dest}"
        fi
    done

    cd -- "$(dirname -- "${_target}")" && pwd
)

_script_dir="$(_resolve_self_dir "${0}")"
_root="$(cd -- "${_script_dir}/../.." && pwd)"
_tmpdir="$(_mk_tmpdir)"

_errors_file="${_tmpdir}/errors.txt"
_readme_skills_tsv="${_tmpdir}/readme_skills.tsv"
_skills_tsv="${_tmpdir}/skills.tsv"
_id_to_name_tsv="${_tmpdir}/id_to_name.tsv"
_changed_skills_file="${_tmpdir}/changed_skills.txt"
_routed_skills_tsv="${_tmpdir}/routed_skills.tsv"
_routed_ids_tsv="${_tmpdir}/routed_ids.tsv"

: > "${_errors_file}"
: > "${_readme_skills_tsv}"
: > "${_skills_tsv}"
: > "${_id_to_name_tsv}"
: > "${_changed_skills_file}"
: > "${_routed_skills_tsv}"
: > "${_routed_ids_tsv}"

# END Terminal colours, constants, and cleanup trap.

# BEGIN General string, lookup, and YAML helpers.

_add_error()
{
    printf "%s\n" "${1}" >> "${_errors_file}"
}

_lower()
(
    printf "%s" "${1}" | sed "y/ABCDEFGHIJKLMNOPQRSTUVWXYZ/abcdefghijklmnopqrstuvwxyz/"
)

_trim()
(
    printf "%s" "${1}" | sed "s/^[ ${_tab}]*//; s/[ ${_tab}]*$//"
)

_strip_ticks()
(
    _v="$(_trim "${1}")"
    _v="${_v#\`}"
    _v="${_v%\`}"
    printf "%s" "${_v}"
)

_collapse_ws()
(
    printf "%s\n" "${1}" \
    | sed \
        "
            s/${_tab}/ /g;
            s/^[ ]*//;
            s/[ ]*$//;
        " \
    | sed -n \
        "
            1h;
            1!H;
            \$ \
            {
                g;
                s/\n/ /g;
                s/[ ][ ]*/ /g;
                s/^[ ]*//;
                s/[ ]*$//;
                p;
            }
        "
)

_normalise_repo_url()
(
    _u="$(_trim "${1}")"
    _u="${_u%/}"

    if
        test "${_u#git@}" != "${_u}" \
        && test "${_u#*:}" != "${_u}"
    then
        _rest="${_u#git@}"
        _host="${_rest%%:*}"
        _path="${_rest#*:}"
        _u="https://${_host}/${_path}"
    fi

    _u="${_u%.git}"
    _lower "${_u}"
)

_is_valid_skill_name()
(
    _name="${1}"

    if
        test -z "${_name}" \
        || test "${#_name}" -gt 64
    then
        exit 1
    fi

    if
        test "${_name#-}" != "${_name}" \
        || test "${_name%-}" != "${_name}" \
        || test "${_name#*--}" != "${_name}"
    then
        exit 1
    fi

    _matched="$(printf "%s\n" "${_name}" | sed -n "/^[a-z0-9][a-z0-9-]*$/p")"

    if
        test -z "${_matched}"
    then
        exit 1
    fi

    exit 0
)

_is_canonical_uuidv4()
(
    _val="${1}"
    _m="$(printf "%s\n" "${_val}" | sed -n "/^[0-9a-f]\{8\}-[0-9a-f]\{4\}-4[0-9a-f]\{3\}-[89ab][0-9a-f]\{3\}-[0-9a-f]\{12\}$/p")"

    if
        test -n "${_m}"
    then
        exit 0
    fi

    exit 1
)

# Extract unique UUIDv4 matches from a file using pure POSIX `sed`.
_extract_uuids_from_file()
(
    _file="${1}"

    sed -n \
        "
            :loop
            /${_uuid_bre}/ \
            {
                h;
                s/^.*\(${_uuid_bre}\).*/\1/p;
                g;
                s/\(.*\)${_uuid_bre}.*/\1/;
                b loop;
            }
        " \
        -- "${_file}" \
    | sort -u
)

# Look up the second column for an exact first-column key in a TSV file.
_tsv_get()
(
    _file="${1}"
    _key="${2}"

    while
        IFS="${_tab}" read -r _k _v _rest
    do
        if
            test "${_k}" = "${_key}"
        then
            printf "%s\n" "${_v}"

            exit 0
        fi
    done \
    < "${_file}"

    exit 1
)

# Check whether an exact first-column key exists in a TSV file.
_tsv_has()
(
    _file="${1}"
    _key="${2}"

    while
        IFS="${_tab}" read -r _k _rest
    do
        if
            test "${_k}" = "${_key}"
        then
            exit 0
        fi
    done \
    < "${_file}"

    exit 1
)

# Check whether an exact line exists in a plain list file.
_list_has()
(
    _file="${1}"
    _val="${2}"

    while
        IFS="" read -r _line \
        || test -n "${_line}"
    do
        if
            test "${_line}" = "${_val}"
        then
            exit 0
        fi
    done \
    < "${_file}"

    exit 1
)

# Verify 4-space indentation and absence of tabs across a YAML snippet file.
_check_four_space_yaml()
{
    _yaml_file="${1}"
    _yaml_label="${2}"
    _lineno="0"

    while
        IFS="" read -r _yline \
        || test -n "${_yline}"
    do
        _lineno="$((_lineno + 1))"
        _ytrim="$(_trim "${_yline}")"

        if
            test -z "${_ytrim}" \
            || test "${_ytrim#\#}" != "${_ytrim}"
        then
            continue
        fi

        _lead="${_yline%%[! ]*}"
        _after_sp="${_yline#"${_lead}"}"

        if
            test "${_after_sp#"${_tab}"}" != "${_after_sp}"
        then
            _add_error "${_yaml_label}: YAML line ${_lineno} uses tabs instead of 4-space indentation"
        elif
            test "$((${#_lead} % 4))" -ne 0
        then
            _add_error "${_yaml_label}: YAML line ${_lineno} uses ${#_lead}-space indentation (expected multiple of 4)"
        fi
    done \
    < "${_yaml_file}"
}

# Strip optional matching single or double outer quotes from a YAML scalar.
_unquote_yaml_scalar()
(
    _s="$(_trim "${1}")"

    if
        test "${#_s}" -ge 2
    then
        if
            test "${_s#\"}" != "${_s}" \
            && test "${_s%\"}" != "${_s}"
        then
            _s="${_s#\"}"
            _s="${_s%\"}"
        elif
            test "${_s#\'}" != "${_s}" \
            && test "${_s%\'}" != "${_s}"
        then
            _s="${_s#\'}"
            _s="${_s%\'}"
        fi
    fi

    printf "%s" "${_s}"
)

# Succeed when every mandatory key in `$2` appears in `$1` in that relative
# order. Extra keys are allowed anywhere.
_meta_order_ok()
{
    _mo_have=" ${1} "
    _mo_rest="${_mo_have}"

    for \
        _mo_req in ${2}
    do
        if
            test "${_mo_rest#* "${_mo_req}" }" = "${_mo_rest}"
        then
            return 1
        fi

        _mo_rest=" ${_mo_rest#* "${_mo_req}" }"
    done

    return 0
}

# Parse a skill frontmatter YAML file into `_fm_*` global variables.
_parse_frontmatter()
{
    _pf_file="${1}"
    _pf_label="${2}"

    _fm_ok="true"
    _fm_keys=""
    _fm_meta_keys=""
    _fm_has_meta="false"
    _fm_has_compat="false"
    _fm_has_allowed="false"
    _fm_allowed_is_string="true"
    _fm_name=""
    _fm_desc=""
    _fm_compat=""
    _fm_allowed=""
    _fm_meta_id=""
    _fm_meta_source=""
    _fm_meta_author=""
    _fm_meta_author_url=""
    _fm_meta_copyright=""

    _pf_cur_key=""
    _pf_block_mode=""
    _pf_in_meta="false"
    _pf_meta_block_ind="-1"
    _pf_lineno="0"

    while
        IFS="" read -r _pf_line \
        || test -n "${_pf_line}"
    do
        _pf_lineno="$((_pf_lineno + 1))"
        _pf_trim="$(_trim "${_pf_line}")"

        if
            test -z "${_pf_trim}" \
            || test "${_pf_trim#\#}" != "${_pf_trim}"
        then
            continue
        fi

        _pf_lead="${_pf_line%%[! ]*}"
        _pf_ind="${#_pf_lead}"

        # Handle indented continuation lines.
        if
            test "${_pf_ind}" -gt 0
        then
            if
                test "${_pf_block_mode}" = "scalar"
            then
                if
                    test "${_pf_cur_key}" = "description"
                then
                    if
                        test -z "${_fm_desc}"
                    then
                        _fm_desc="${_pf_trim}"
                    else
                        _fm_desc="${_fm_desc} ${_pf_trim}"
                    fi
                elif
                    test "${_pf_cur_key}" = "compatibility"
                then
                    if
                        test -z "${_fm_compat}"
                    then
                        _fm_compat="${_pf_trim}"
                    else
                        _fm_compat="${_fm_compat} ${_pf_trim}"
                    fi
                elif
                    test "${_pf_cur_key}" = "allowed-tools"
                then
                    if
                        test -z "${_fm_allowed}"
                    then
                        _fm_allowed="${_pf_trim}"
                    else
                        _fm_allowed="${_fm_allowed} ${_pf_trim}"
                    fi
                fi

                continue
            elif
                test "${_pf_in_meta}" = "true"
            then
                # Skip continuation lines of a `>-` block scalar.
                if
                    test "${_pf_meta_block_ind}" -ge 0 \
                    && test "${_pf_ind}" -gt "${_pf_meta_block_ind}"
                then
                    continue
                fi

                _pf_meta_block_ind="-1"

                if
                    test "${_pf_trim#*:}" = "${_pf_trim}"
                then
                    _add_error "${_pf_label}: YAML parse error in metadata at line ${_pf_lineno}"
                    _fm_ok="false"

                    continue
                fi

                _mk="$(_trim "${_pf_trim%%:*}")"
                _mv="$(_unquote_yaml_scalar "${_pf_trim#*:}")"

                if
                    test "${_mv}" = ">" \
                    || test "${_mv}" = ">-" \
                    || test "${_mv}" = "|" \
                    || test "${_mv}" = "|-"
                then
                    _pf_meta_block_ind="${_pf_ind}"
                fi

                if
                    test -z "${_fm_meta_keys}"
                then
                    _fm_meta_keys="${_mk}"
                else
                    _fm_meta_keys="${_fm_meta_keys} ${_mk}"
                fi

                if
                    test "${_mk}" = "id"
                then
                    _fm_meta_id="${_mv}"
                elif
                    test "${_mk}" = "source"
                then
                    _fm_meta_source="${_mv}"
                elif
                    test "${_mk}" = "author"
                then
                    _fm_meta_author="${_mv}"
                elif
                    test "${_mk}" = "author-url"
                then
                    _fm_meta_author_url="${_mv}"
                elif
                    test "${_mk}" = "copyright"
                then
                    _fm_meta_copyright="${_mv}"
                fi

                continue
            elif
                test "${_pf_cur_key}" = "allowed-tools" \
                && test "${_pf_trim#- }" != "${_pf_trim}"
            then
                _fm_allowed_is_string="false"

                continue
            fi

            continue
        fi

        # Top-level key at column 0.
        _pf_block_mode=""
        _pf_in_meta="false"

        if
            test "${_pf_line#*:}" = "${_pf_line}"
        then
            _add_error "${_pf_label}: YAML parse error at line ${_pf_lineno}: missing ':'"
            _fm_ok="false"

            continue
        fi

        _pf_cur_key="$(_trim "${_pf_line%%:*}")"
        _pf_raw_val="$(_trim "${_pf_line#*:}")"

        if
            test -z "${_fm_keys}"
        then
            _fm_keys="${_pf_cur_key}"
        else
            _fm_keys="${_fm_keys} ${_pf_cur_key}"
        fi

        if
            test "${_pf_cur_key}" = "metadata"
        then
            _fm_has_meta="true"
            _pf_in_meta="true"

            continue
        fi

        if
            test "${_pf_raw_val}" = ">" \
            || test "${_pf_raw_val}" = ">-" \
            || test "${_pf_raw_val}" = "|" \
            || test "${_pf_raw_val}" = "|-"
        then
            _pf_block_mode="scalar"

            if
                test "${_pf_cur_key}" = "compatibility"
            then
                _fm_has_compat="true"
            elif
                test "${_pf_cur_key}" = "allowed-tools"
            then
                _fm_has_allowed="true"
            fi

            continue
        fi

        _pf_val="$(_unquote_yaml_scalar "${_pf_raw_val}")"

        if
            test "${_pf_cur_key}" = "name"
        then
            _fm_name="${_pf_val}"
        elif
            test "${_pf_cur_key}" = "description"
        then
            _fm_desc="${_pf_val}"
        elif
            test "${_pf_cur_key}" = "compatibility"
        then
            _fm_has_compat="true"
            _fm_compat="${_pf_val}"
        elif
            test "${_pf_cur_key}" = "allowed-tools"
        then
            _fm_has_allowed="true"
            _fm_allowed="${_pf_val}"

            if
                test "${_pf_raw_val#\[}" != "${_pf_raw_val}"
            then
                _fm_allowed_is_string="false"
            fi
        fi
    done \
    < "${_pf_file}"
}

# Parse one `Use skill:` YAML block file into `_ub_*` globals.
_parse_use_block()
{
    _ub_file="${1}"
    _ub_label="${2}"

    _ub_ok="true"
    _ub_skill=""
    _ub_id=""
    _ub_fb=""
    _ub_in_block="false"
    _ub_lineno="0"

    while
        IFS="" read -r _ub_line \
        || test -n "${_ub_line}"
    do
        _ub_lineno="$((_ub_lineno + 1))"
        _ub_trim="$(_trim "${_ub_line}")"

        if
            test -z "${_ub_trim}" \
            || test "${_ub_trim#\#}" != "${_ub_trim}"
        then
            continue
        fi

        _ub_lead="${_ub_line%%[! ]*}"

        if
            test "${#_ub_lead}" -gt 0
        then
            if
                test "${_ub_in_block}" != "true"
            then
                _add_error "${_ub_label}: unexpected indentation at line ${_ub_lineno}"
                _ub_ok="false"
            fi

            continue
        fi

        _ub_in_block="false"

        if
            test "${_ub_line#*:}" = "${_ub_line}"
        then
            _add_error "${_ub_label}: YAML parse error at line ${_ub_lineno}"
            _ub_ok="false"

            continue
        fi

        _ub_k="$(_trim "${_ub_line%%:*}")"
        _ub_rv="$(_trim "${_ub_line#*:}")"

        if
            test -z "${_ub_rv}" \
            || test "${_ub_rv}" = "|" \
            || test "${_ub_rv}" = "|-" \
            || test "${_ub_rv}" = ">" \
            || test "${_ub_rv}" = ">-"
        then
            _ub_in_block="true"

            continue
        fi

        _ub_v="$(_unquote_yaml_scalar "${_ub_rv}")"

        if
            test "${_ub_k}" = "skill"
        then
            _ub_skill="${_ub_v}"
        elif
            test "${_ub_k}" = "metadata.id"
        then
            _ub_id="${_ub_v}"
        elif
            test "${_ub_k}" = "fallback"
        then
            _ub_fb="${_ub_v}"
        fi
    done \
    < "${_ub_file}"
}

# Extract all `Use skill:` YAML blocks from a body file into numbered files.
# Prints the count of extracted blocks to stdout.
_extract_use_blocks()
(
    _body_file="${1}"
    _out_prefix="${2}"
    _state="0"
    _count="0"
    _cur_file=""

    while
        IFS="" read -r _line \
        || test -n "${_line}"
    do
        if
            test "${_state}" = "0"
        then
            if
                test "${_line}" = "Use skill:"
            then
                _state="1"
            fi
        elif
            test "${_state}" = "1"
        then
            if
                test -z "${_line}"
            then
                _state="2"
            else
                _state="0"
            fi
        elif
            test "${_state}" = "2"
        then
            if
                test "${_line}" = "\`\`\`yaml"
            then
                _count="$((_count + 1))"
                _cur_file="${_out_prefix}_${_count}.yml"
                : > "${_cur_file}"
                _state="3"
            else
                _state="0"
            fi
        elif
            test "${_state}" = "3"
        then
            if
                test "${_line}" = "\`\`\`"
            then
                _state="0"
            else
                printf "%s\n" "${_line}" >> "${_cur_file}"
            fi
        fi
    done \
    < "${_body_file}"

    printf "%s\n" "${_count}"
)

# Parse copyright start and end year into stdout as `START END`, or fail.
_parse_copyright_years()
(
    _txt="${1}"

    # Check en-dash range, ASCII hyphen range, and single year separately.
    _range="$(printf "%s\n" "${_txt}" | sed -n "s/.*\([0-9]\{4\}\)${_en_dash}\([0-9]\{4\}\).*/\1 \2/p")"

    if
        test -n "${_range}"
    then
        printf "%s\n" "${_range}"

        exit 0
    fi

    _range="$(printf "%s\n" "${_txt}" | sed -n "s/.*\([0-9]\{4\}\)-\([0-9]\{4\}\).*/\1 \2/p")"

    if
        test -n "${_range}"
    then
        printf "%s\n" "${_range}"

        exit 0
    fi

    _single="$(printf "%s\n" "${_txt}" | sed -n "s/.*\([0-9]\{4\}\).*/\1/p")"

    if
        test -n "${_single}"
    then
        printf "%s %s\n" "${_single}" "${_single}"

        exit 0
    fi

    exit 1
)

# END General string, lookup, and YAML helpers.

# BEGIN Detect repository metadata and changed skill directories.

_agents_path="${_root}/AGENTS.md"
_readme_path="${_root}/README.md"

if
    ! test -s "${_agents_path}"
then
    _add_error "Missing or empty AGENTS.md at repository root"
fi

if
    ! test -s "${_readme_path}"
then
    _add_error "Missing or empty README.md at repository root"
fi

_detect_repo_url()
(
    if
        test -n "${GITHUB_SERVER_URL:-}" \
        && test -n "${GITHUB_REPOSITORY:-}"
    then
        _normalise_repo_url "${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}"

        exit 0
    fi

    _origin="$(git -C "${_root}" remote get-url origin 2> /dev/null || :)"

    if
        test -n "${_origin}"
    then
        _normalise_repo_url "${_origin}"

        exit 0
    fi

    if
        test -f "${_agents_path}"
    then
        _from_agents="$(sed -n "s/.*\(https:\/\/[^ )>]*\).*/\1/p" -- "${_agents_path}" | sed -n "1p")"

        if
            test -n "${_from_agents}"
        then
            _normalise_repo_url "${_from_agents}"

            exit 0
        fi
    fi

    exit 0
)

_repo_url="$(_detect_repo_url)"
_agents_slug=""
_agents_branch=""
_expected_raw_base=""

if
    test -f "${_agents_path}"
then
    _agents_slug="$(sed -n "s/.*https:\/\/github\.com\/\([A-Za-z0-9_.-]*\/[A-Za-z0-9_.-]*\).*/\1/p" -- "${_agents_path}" | sed -n "1p")"
    _agents_branch="$(sed -n "s/.*on branch \`\([^\`]*\)\`.*/\1/p" -- "${_agents_path}" | sed -n "1p")"

    if
        test -n "${_agents_slug}" \
        && test -n "${_agents_branch}"
    then
        _expected_raw_base="https://raw.githubusercontent.com/${_agents_slug}/${_agents_branch}"
    fi
fi

_current_year="$(date -u +%Y)"

_collect_changed_paths()
{
    while
        IFS="" read -r _cp_line \
        || test -n "${_cp_line}"
    do
        if
            test "${_cp_line#skills/}" != "${_cp_line}"
        then
            _cp_rest="${_cp_line#skills/}"
            _cp_dir="${_cp_rest%%/*}"

            if
                test -n "${_cp_dir}" \
                && ! _list_has "${_changed_skills_file}" "${_cp_dir}"
            then
                printf "%s\n" "${_cp_dir}" >> "${_changed_skills_file}"
            fi
        fi
    done
}

if
    test "${EVENT_NAME:-}" = "pull_request" \
    && test -n "${BASE_REF:-}"
then
    git -C "${_root}" diff --name-only "origin/${BASE_REF}...HEAD" 2> /dev/null | _collect_changed_paths || :
elif
    test "${EVENT_NAME:-}" = "push" \
    && test -n "${BEFORE_SHA:-}" \
    && test "${BEFORE_SHA}" != "0000000000000000000000000000000000000000"
then
    git -C "${_root}" diff --name-only "${BEFORE_SHA}..HEAD" 2> /dev/null | _collect_changed_paths || :
else
    git -C "${_root}" diff --name-only HEAD 2> /dev/null | _collect_changed_paths || :
    git -C "${_root}" ls-files --others --exclude-standard skills 2> /dev/null | _collect_changed_paths || :

    if
        ! test -s "${_changed_skills_file}"
    then
        git -C "${_root}" diff --name-only "HEAD~1..HEAD" 2> /dev/null | _collect_changed_paths || :
    fi
fi

# END Detect repository metadata and changed skill directories.

# BEGIN Step 1: Validate workflow YAML files and `.agents/skills.json`.

if
    test -d "${_root}/.github/workflows"
then
    for \
        _wf in "${_root}/.github/workflows/"*.yml "${_root}/.github/workflows/"*.yaml
    do
        if
            ! test -f "${_wf}"
        then
            continue
        fi

        _wf_rel="${_wf#"${_root}/"}"
        _has_jobs="$(sed -n "/^jobs:[ ]*$/p" -- "${_wf}")"

        if
            test -z "${_has_jobs}"
        then
            _add_error "${_wf_rel}: missing top-level 'jobs' mapping"
        fi

        _wf_tabs="$(sed -n "/${_tab}/p" -- "${_wf}" | sed -n "1p")"

        if
            test -n "${_wf_tabs}"
        then
            _add_error "${_wf_rel}: contains tab characters in YAML"
        fi

        if
            command -v ruby > /dev/null 2>&1
        then
            if
                ! ruby -ryaml -e "YAML.safe_load(File.read(ARGV[0]))" -- "${_wf}" > /dev/null 2>&1
            then
                _add_error "${_wf_rel}: YAML syntax error reported by ruby"
            fi
        fi
    done
fi

_skills_manifest="${_root}/.agents/skills.json"

if
    test -f "${_skills_manifest}"
then
    _has_entries="$(sed -n "/\"entries\"[ ]*:[ ]*\[/p" -- "${_skills_manifest}")"
    _entry_count="0"

    if
        test -z "${_has_entries}"
    then
        _add_error ".agents/skills.json: 'entries' must be a non-empty list"
    else
        _paths_tmp="${_tmpdir}/manifest_paths.txt"
        sed -n "s/.*\"path\"[ ]*:[ ]*\"\([^\"]*\)\".*/\1/p" -- "${_skills_manifest}" > "${_paths_tmp}"

        while
            IFS="" read -r _ep \
            || test -n "${_ep}"
        do
            _entry_count="$((_entry_count + 1))"

            if
                test -z "${_ep}" \
                || ! test -d "${_root}/${_ep}"
            then
                _add_error ".agents/skills.json: entry path '${_ep}' is not an existing directory"
            fi
        done \
        < "${_paths_tmp}"

        if
            test "${_entry_count}" -eq 0
        then
            _add_error ".agents/skills.json: 'entries' must be a non-empty list"
        fi
    fi
fi

# END Step 1: Validate workflow YAML files and `.agents/skills.json`.

# BEGIN Step 2: Parse README.md skills table.

if
    test -f "${_readme_path}"
then
    while
        IFS="" read -r _rline \
        || test -n "${_rline}"
    do
        if
            test "${_rline#|}" != "${_rline}" \
            && test "${_rline%|}" != "${_rline}"
        then
            _rinner="${_rline#|}"
            _rinner="${_rinner%|}"
            _c1="${_rinner%%|*}"
            _rem="${_rinner#*|}"

            if
                test "${_rem#*|}" = "${_rem}"
            then
                continue
            fi

            _c2="${_rem%%|*}"
            _c3="${_rem#*|}"

            if
                test "${_c3#*|}" != "${_c3}"
            then
                continue
            fi

            _c1_trim="$(_trim "${_c1}")"

            if
                test "${_c1_trim#\`}" != "${_c1_trim}" \
                && test "${_c1_trim%\`}" != "${_c1_trim}"
            then
                _rs_name="$(_strip_ticks "${_c1_trim}")"
                _rs_src="$(_trim "${_c2}")"

                if
                    _tsv_has "${_readme_skills_tsv}" "${_rs_name}"
                then
                    _add_error "README.md: duplicate skill row '${_rs_name}'"
                else
                    printf "%s%s%s\n" "${_rs_name}" "${_tab}" "${_rs_src}" >> "${_readme_skills_tsv}"
                fi
            fi
        fi
    done \
    < "${_readme_path}"
fi

# END Step 2: Parse README.md skills table.

# BEGIN Step 3: Validate every `skills/*/SKILL.md`.

_skill_count="0"
_orig_count="0"
_skill_list_file="${_tmpdir}/skill_mds.txt"
find "${_root}/skills" -mindepth 2 -maxdepth 2 -type f -name "SKILL.md" 2> /dev/null | sort > "${_skill_list_file}"

if
    ! test -s "${_skill_list_file}"
then
    _add_error "No skills found under skills/*/SKILL.md"
fi

while
    IFS="" read -r _skill_md \
    || test -n "${_skill_md}"
do
    if
        test -z "${_skill_md}"
    then
        continue
    fi

    _skill_count="$((_skill_count + 1))"
    _rel="${_skill_md#"${_root}/"}"
    _sdir="$(dirname -- "${_skill_md}")"
    _folder="$(basename -- "${_sdir}")"

    _first_line="$(sed -n "1p" -- "${_skill_md}")"

    if
        test "${_first_line}" != "---"
    then
        _add_error "${_rel}: missing valid YAML frontmatter delimited by '---'"

        continue
    fi

    _fm_file="${_tmpdir}/fm_${_folder}.yml"
    _body_file="${_tmpdir}/body_${_folder}.md"
    : > "${_fm_file}"
    : > "${_body_file}"

    _split_state="0"
    _saw_end="false"

    while
        IFS="" read -r _sline \
        || test -n "${_sline}"
    do
        if
            test "${_split_state}" = "0"
        then
            _split_state="1"

            continue
        elif
            test "${_split_state}" = "1"
        then
            if
                test "${_sline}" = "---"
            then
                _split_state="2"
                _saw_end="true"
            else
                printf "%s\n" "${_sline}" >> "${_fm_file}"
            fi
        else
            printf "%s\n" "${_sline}" >> "${_body_file}"
        fi
    done \
    < "${_skill_md}"

    if
        test "${_saw_end}" != "true"
    then
        _add_error "${_rel}: missing closing '---' YAML frontmatter delimiter"

        continue
    fi

    _parse_frontmatter "${_fm_file}" "${_rel}"

    if
        test "${_fm_ok}" != "true"
    then
        continue
    fi

    if
        test "${_fm_name}" != "${_folder}"
    then
        _add_error "${_rel}: frontmatter name '${_fm_name}' does not match directory '${_folder}'"
    fi

    if
        ! _is_valid_skill_name "${_fm_name}"
    then
        _add_error "${_rel}: invalid skill name '${_fm_name}'"
    fi

    _desc_len="${#_fm_desc}"

    if
        test "${_desc_len}" -lt 1 \
        || test "${_desc_len}" -gt 1024
    then
        _add_error "${_rel}: description length ${_desc_len} outside 1..1024"
    fi

    if
        test "${_fm_has_allowed}" = "true" \
        && test "${_fm_allowed_is_string}" != "true"
    then
        _add_error "${_rel}: allowed-tools must be a string"
    fi

    if
        test "${_fm_has_compat}" = "true"
    then
        _compat_norm="$(_collapse_ws "${_fm_compat}")"
        _compat_len="${#_compat_norm}"

        if
            test "${_compat_len}" -lt 1 \
            || test "${_compat_len}" -gt 500
        then
            _add_error "${_rel}: compatibility length ${_compat_len} outside 1..500"
        fi
    fi

    _is_third_party="false"

    if
        test -f "${_sdir}/NOTICE" \
        || test -f "${_sdir}/LICENSE"
    then
        _is_third_party="true"
    fi

    if
        _readme_src="$(_tsv_get "${_readme_skills_tsv}" "${_folder}")"
    then
        _readme_is_tp="false"

        if
            test "${_readme_src}" != "Original"
        then
            _readme_is_tp="true"
        fi

        if
            test "${_is_third_party}" != "${_readme_is_tp}"
        then
            _add_error "${_rel}: third-party status mismatch between folder NOTICE/LICENSE (${_is_third_party}) and README.md Source column ('${_readme_src}')"
        fi
    fi

    if
        test "${_is_third_party}" = "true"
    then
        printf "%s%s%s%s%s%s%s\n" "${_folder}" "${_tab}" "none" "${_tab}" "skills/${_folder}/SKILL.md" "${_tab}" "true" >> "${_skills_tsv}"

        continue
    fi

    # Original skill strict checks.
    _orig_count="$((_orig_count + 1))"

    # Require the mandatory top-level fields in order; allow any extra fields.
    _prev_pos="0"

    for \
        _req in name description metadata
    do
        _pos="0"
        _idx="0"

        for \
            _k in ${_fm_keys}
        do
            _idx="$((_idx + 1))"

            if
                test "${_k}" = "${_req}" \
                && test "${_pos}" -eq 0
            then
                _pos="${_idx}"
            fi
        done

        if
            test "${_pos}" -eq 0
        then
            _add_error "${_rel}: missing mandatory frontmatter field '${_req}'"
        elif
            test "${_pos}" -lt "${_prev_pos}"
        then
            _add_error "${_rel}: mandatory frontmatter field '${_req}' is out of order"
        else
            _prev_pos="${_pos}"
        fi
    done

    _check_four_space_yaml "${_fm_file}" "${_rel}"

    if
        test "${_fm_has_meta}" != "true"
    then
        _add_error "${_rel}: missing 'metadata' mapping"

        continue
    fi

    if
        ! _meta_order_ok "${_fm_meta_keys}" "${_expected_meta_order} ${_expected_routing_meta}"
    then
        _add_error "${_rel}: mandatory metadata keys must appear in the order '${_expected_meta_order} ${_expected_routing_meta}', got '${_fm_meta_keys}'"
    fi

    if
        test -z "${_fm_meta_id}"
    then
        _add_error "${_rel}: metadata.id must be a non-empty string"
    fi

    if
        test -z "${_fm_meta_source}"
    then
        _add_error "${_rel}: metadata.source must be a non-empty string"
    fi

    if
        test -z "${_fm_meta_author}"
    then
        _add_error "${_rel}: metadata.author must be a non-empty string"
    fi

    if
        test -z "${_fm_meta_author_url}"
    then
        _add_error "${_rel}: metadata.author-url must be a non-empty string"
    fi

    if
        test -z "${_fm_meta_copyright}"
    then
        _add_error "${_rel}: metadata.copyright must be a non-empty string"
    fi

    if
        ! _is_canonical_uuidv4 "${_fm_meta_id}"
    then
        _add_error "${_rel}: metadata.id '${_fm_meta_id}' is not canonical lowercase UUIDv4"
    fi

    if
        _existing_owner="$(_tsv_get "${_id_to_name_tsv}" "${_fm_meta_id}")"
    then
        _add_error "${_rel}: duplicate metadata.id '${_fm_meta_id}' (already used by '${_existing_owner}')"
    else
        printf "%s%s%s\n" "${_fm_meta_id}" "${_tab}" "${_folder}" >> "${_id_to_name_tsv}"
    fi

    # Verify body headers directly under `# Title`.
    _ne1=""
    _ne2=""
    _ne3=""
    _ne_cnt="0"

    while
        IFS="" read -r _bline \
        || test -n "${_bline}"
    do
        _btrim="$(_trim "${_bline}")"

        if
            test -z "${_btrim}"
        then
            continue
        fi

        _ne_cnt="$((_ne_cnt + 1))"

        if
            test "${_ne_cnt}" -eq 1
        then
            _ne1="${_bline}"
        elif
            test "${_ne_cnt}" -eq 2
        then
            _ne2="${_bline}"
        elif
            test "${_ne_cnt}" -eq 3
        then
            _ne3="${_bline}"

            break
        fi
    done \
    < "${_body_file}"

    if
        test "${_ne_cnt}" -lt 2 \
        || test "${_ne1#\# }" = "${_ne1}"
    then
        _add_error "${_rel}: missing '# Title' heading at top of body"
    elif
        test "${_ne2}" != "\`metadata.id\`: \`${_fm_meta_id}\`"
    then
        _add_error "${_rel}: body line 2 must be '\`metadata.id\`: \`${_fm_meta_id}\`', got '${_ne2}'"
    fi

    if
        test "${_fm_has_compat}" = "true"
    then
        _compat_norm="$(_collapse_ws "${_fm_compat}")"

        if
            test "${_ne3}" != "\`compatibility\`: ${_compat_norm}"
        then
            _add_error "${_rel}: body line 3 must be '\`compatibility\`: ${_compat_norm}', got '${_ne3:-<missing>}'"
        fi
    else
        if
            test "${_ne3#\`compatibility\`:}" != "${_ne3}"
        then
            _add_error "${_rel}: body declares '\`compatibility\`:' header without frontmatter compatibility"
        fi
    fi

    # Verify copyright years for skills owned by this repository.
    if
        _years="$(_parse_copyright_years "${_fm_meta_copyright}")"
    then
        _start_yr="${_years%% *}"
        _end_yr="${_years#* }"

        if
            test "${_end_yr}" -lt "${_start_yr}"
        then
            _add_error "${_rel}: metadata.copyright has invalid year range ${_start_yr}..${_end_yr}"
        fi

        _src_norm="$(_normalise_repo_url "${_fm_meta_source}")"

        if
            test -n "${_repo_url}" \
            && test "${_src_norm}" = "${_repo_url}"
        then
            if
                _list_has "${_changed_skills_file}" "${_folder}"
            then
                if
                    test "${_end_yr}" -ne "${_current_year}"
                then
                    _add_error "${_rel}: skill is new or modified in ${_current_year} and metadata.source matches ${_repo_url}, but metadata.copyright end year is ${_end_yr} (expected ${_current_year})"
                fi
            else
                _git_yr="$(git -C "${_root}" log -1 --format=%ad --date=format:%Y -- "${_sdir}" 2> /dev/null || :)"
                _git_yr_clean="$(printf "%s\n" "${_git_yr}" | sed -n "/^[0-9]\{4\}$/p")"

                if
                    test -n "${_git_yr_clean}" \
                    && test "${_end_yr}" -lt "${_git_yr_clean}"
                then
                    _add_error "${_rel}: metadata.source matches ${_repo_url} and last git modification year is ${_git_yr_clean}, but metadata.copyright end year is ${_end_yr}"
                fi
            fi
        fi
    else
        _add_error "${_rel}: metadata.copyright '${_fm_meta_copyright}' is missing a 4-digit year"
    fi

    # Extract `Use skill:` blocks and require the 2-line resolution rule.
    _ub_count="$(_extract_use_blocks "${_body_file}" "${_tmpdir}/ub_${_folder}")"

    if
        test "${_ub_count}" -gt 0 \
        && test "${_folder}" != "modular-skills"
    then
        _has_rule="false"

        while
            IFS="" read -r _bline \
            || test -n "${_bline}"
        do
            if
                test "${_bline}" = "${_resolution_rule}"
            then
                _has_rule="true"

                break
            fi
        done \
        < "${_body_file}"

        if
            test "${_has_rule}" != "true"
        then
            _add_error "${_rel}: uses other skills but is missing the exact 2-line resolution rule"
        fi
    fi

    printf "%s%s%s%s%s%s%s%s%s\n" \
        "${_folder}" "${_tab}" "${_fm_meta_id}" "${_tab}" "skills/${_folder}/SKILL.md" "${_tab}" "false" "${_tab}" "${_ub_count}" \
        >> "${_skills_tsv}"
done \
< "${_skill_list_file}"

# END Step 3: Validate every `skills/*/SKILL.md`.

# BEGIN Step 4: Validate all `Use skill:` blocks and stray UUIDs.

_skills_lookup_tsv="${_tmpdir}/skills_lookup.tsv"
cp -- "${_skills_tsv}" "${_skills_lookup_tsv}"

while
    IFS="${_tab}" read -r _folder _sid _rel _is_tp _ub_count
do
    if
        test "${_is_tp}" = "true"
    then
        continue
    fi

    _allowed_uuids="${_tmpdir}/allowed_${_folder}.txt"
    printf "%s\n" "${_sid}" > "${_allowed_uuids}"

    _idx="1"

    while
        test "${_idx}" -le "${_ub_count:-0}"
    do
        _ub_file="${_tmpdir}/ub_${_folder}_${_idx}.yml"
        _ub_label="${_rel} Use skill block #${_idx}"

        _check_four_space_yaml "${_ub_file}" "${_ub_label}"
        _parse_use_block "${_ub_file}" "${_ub_label}"

        if
            test "${_ub_ok}" = "true"
        then
            if
                test "${_folder}" = "modular-skills" \
                && test "${_ub_id}" = "${_placeholder_uuid}"
            then
                _idx="$((_idx + 1))"

                continue
            fi

            if
                test -z "${_ub_skill}"
            then
                _add_error "${_ub_label}: missing required field 'skill'"
            fi

            if
                test -z "${_ub_id}"
            then
                _add_error "${_ub_label}: missing required field 'metadata.id'"
            elif
                ! _is_canonical_uuidv4 "${_ub_id}"
            then
                _add_error "${_ub_label}: metadata.id '${_ub_id}' is not canonical lowercase UUIDv4"
            else
                printf "%s\n" "${_ub_id}" >> "${_allowed_uuids}"
            fi

            if
                test -z "${_ub_fb}"
            then
                _add_error "${_ub_label}: missing required field 'fallback'"
            fi

            _is_same_repo="false"

            if
                _tsv_has "${_id_to_name_tsv}" "${_ub_id}" \
                || _tsv_has "${_skills_lookup_tsv}" "${_ub_skill}"
            then
                _is_same_repo="true"
            elif
                test -n "${_expected_raw_base}" \
                && test "${_ub_fb#"${_expected_raw_base}/"}" != "${_ub_fb}"
            then
                _is_same_repo="true"
            fi

            if
                test "${_is_same_repo}" = "true"
            then
                if
                    _canon="$(_tsv_get "${_id_to_name_tsv}" "${_ub_id}")"
                then
                    if
                        test "${_ub_id}" = "${_sid}"
                    then
                        _add_error "${_ub_label}: skill '${_folder}' references its own metadata.id '${_sid}'"
                    fi

                    if
                        test "${_ub_skill}" != "${_canon}"
                    then
                        _add_error "${_ub_label}: skill name mismatch for id '${_ub_id}': referenced '${_ub_skill}' != canonical '${_canon}'"
                    fi

                    if
                        test -n "${_expected_raw_base}"
                    then
                        _exp_fb="${_expected_raw_base}/skills/${_canon}/SKILL.md"

                        if
                            test "${_ub_fb}" != "${_exp_fb}"
                        then
                            _add_error "${_ub_label}: fallback '${_ub_fb}' != expected '${_exp_fb}'"
                        fi
                    fi
                else
                    _add_error "${_ub_label}: metadata.id '${_ub_id}' does not match any skill in this repository"
                fi
            fi
        fi

        _idx="$((_idx + 1))"
    done

    if
        test "${_folder}" != "modular-skills"
    then
        _body_uuids="${_tmpdir}/body_uuids_${_folder}.txt"
        _extract_uuids_from_file "${_tmpdir}/body_${_folder}.md" > "${_body_uuids}"

        while
            IFS="" read -r _fu \
            || test -n "${_fu}"
        do
            if
                test -z "${_fu}"
            then
                continue
            fi

            if
                _fu_owner="$(_tsv_get "${_id_to_name_tsv}" "${_fu}")" \
                && ! _list_has "${_allowed_uuids}" "${_fu}"
            then
                _add_error "${_rel}: references known skill UUID '${_fu}' (${_fu_owner}) outside its own header or a canonical 'Use skill:' block"
            fi
        done \
        < "${_body_uuids}"
    fi
done \
< "${_skills_tsv}"

# END Step 4: Validate all `Use skill:` blocks and stray UUIDs.

# BEGIN Step 5: Validate 1-to-1 sync across `AGENTS.md`, `.agents/routes/*.md`, `skills/`, and `README.md`.

_listed_routes="${_tmpdir}/listed_routes.txt"
_actual_routes="${_tmpdir}/actual_routes.txt"

if
    test -f "${_agents_path}"
then
    sed -n "s/^|[ ]*\`[^\`]*\`[ ]*|[ ]*\`\(\.agents\/routes\/[^\`]*\.md\)\`[ ]*|.*/\1/p" -- "${_agents_path}" | sort > "${_listed_routes}"
else
    : > "${_listed_routes}"
fi

find "${_root}/.agents/routes" -maxdepth 1 -type f -name "*.md" 2> /dev/null \
| sed "s#^${_root}/##" \
| sort > "${_actual_routes}"

if
    ! cmp -s "${_listed_routes}" "${_actual_routes}"
then
    _add_error "AGENTS.md route table mismatch against .agents/routes/*.md"
fi

_route_count="$(wc -l < "${_actual_routes}" | sed "s/[ ]//g")"

while
    IFS="" read -r _rp \
    || test -n "${_rp}"
do
    if
        test -z "${_rp}"
    then
        continue
    fi

    _rp_abs="${_root}/${_rp}"
    _tbl_tmp="${_tmpdir}/route_tbl.txt"
    sed -n "/^|/p" -- "${_rp_abs}" > "${_tbl_tmp}"
    _tbl_cnt="$(wc -l < "${_tbl_tmp}" | sed "s/[ ]//g")"

    if
        test "${_tbl_cnt}" -lt 3
    then
        _add_error "${_rp}: missing routing markdown table"

        continue
    fi

    _hdr_raw="$(sed -n "1p" -- "${_tbl_tmp}")"
    _hdr_norm="$(printf "%s\n" "${_hdr_raw}" | sed "s/^|//; s/|$//; s/[ ]*|[ ]*/|/g; s/^[ ]*//; s/[ ]*$//")"

    if
        test "${_hdr_norm}" != "${_expected_route_hdr}"
    then
        _add_error "${_rp}: headers '${_hdr_norm}' != '${_expected_route_hdr}'"

        continue
    fi

    _row_uuids="${_tmpdir}/row_uuids.txt"
    : > "${_row_uuids}"
    _rnum="0"

    while
        IFS="" read -r _row \
        || test -n "${_row}"
    do
        _rnum="$((_rnum + 1))"

        if
            test "${_rnum}" -le 2
        then
            continue
        fi

        _rclean="${_row#|}"
        _rclean="${_rclean%|}"

        # Split exact 6 pipe-delimited columns using parameter expansion.
        _c1="${_rclean%%|*}"; _rem="${_rclean#*|}"
        _c2="${_rem%%|*}"; _rem="${_rem#*|}"
        _c3="${_rem%%|*}"; _rem="${_rem#*|}"
        _c4="${_rem%%|*}"; _rem="${_rem#*|}"
        _c5="${_rem%%|*}"; _rem="${_rem#*|}"
        _c6="${_rem}"

        if
            test "${_c6#*|}" != "${_c6}" \
            || test "${_rclean}" = "${_c1}"
        then
            _add_error "${_rp}: malformed table row: ${_row}"

            continue
        fi

        _sname="$(_strip_ticks "${_c1}")"
        _sid="$(_strip_ticks "${_c2}")"
        _rpath="$(_strip_ticks "${_c3}")"
        _purpose="$(_strip_ticks "${_c4}")"
        _trig="$(_strip_ticks "${_c5}")"
        _act="$(_strip_ticks "${_c6}")"

        if
            _tsv_has "${_routed_skills_tsv}" "${_sname}"
        then
            _add_error "${_rp}: duplicate routed skill '${_sname}'"
        else
            printf "%s%s%s%s%s%s%s\n" "${_sname}" "${_tab}" "${_sid}" "${_tab}" "${_rpath}" "${_tab}" "${_act}" >> "${_routed_skills_tsv}"
        fi

        if
            test "${_sid}" != "none"
        then
            printf "%s\n" "${_sid}" >> "${_row_uuids}"

            if
                _tsv_has "${_routed_ids_tsv}" "${_sid}"
            then
                _add_error "${_rp}: duplicate metadata.id '${_sid}' in routing tables"
            else
                printf "%s%s%s\n" "${_sid}" "${_tab}" "${_sname}" >> "${_routed_ids_tsv}"
            fi

            if
                _canon="$(_tsv_get "${_id_to_name_tsv}" "${_sid}")"
            then
                if
                    test "${_canon}" != "${_sname}"
                then
                    _add_error "${_rp}: skill name mismatch for id '${_sid}': route has '${_sname}' != canonical '${_canon}'"
                fi
            else
                _add_error "${_rp}: routed metadata.id '${_sid}' does not match any skill in skills/"
            fi
        fi

        if
            _sk_id="$(_tsv_get "${_skills_tsv}" "${_sname}")"
        then
            if
                test "${_sid}" != "${_sk_id}"
            then
                _add_error "${_rp}: id mismatch for '${_sname}': '${_sid}' != '${_sk_id}'"
            fi

            if
                test "${_rpath}" != "skills/${_sname}/SKILL.md"
            then
                _add_error "${_rp}: relative_path mismatch for '${_sname}': '${_rpath}' != 'skills/${_sname}/SKILL.md'"
            fi
        else
            _add_error "${_rp}: routes unknown skill '${_sname}'"
        fi

        if
            test -z "${_purpose}" \
            || test -z "${_trig}"
        then
            _add_error "${_rp}: empty purpose or trigger_condition for '${_sname}'"
        fi

        if
            test "${_act}" != "auto" \
            && test "${_act}" != "ask" \
            && test "${_act}" != "manual"
        then
            _add_error "${_rp}: invalid activation '${_act}' for '${_sname}'"
        fi
    done \
    < "${_tbl_tmp}"

    # Verify no stray UUIDs appear outside validated table rows.
    _route_all_uuids="${_tmpdir}/route_all_uuids.txt"
    _extract_uuids_from_file "${_rp_abs}" > "${_route_all_uuids}"

    while
        IFS="" read -r _ru \
        || test -n "${_ru}"
    do
        if
            test -z "${_ru}"
        then
            continue
        fi

        if
            ! _list_has "${_row_uuids}" "${_ru}"
        then
            _add_error "${_rp}: unexpected UUID outside validated rows: '${_ru}'"
        fi
    done \
    < "${_route_all_uuids}"
done \
< "${_actual_routes}"

# Compare exact skill sets across `skills/`, `.agents/routes/`, and `README.md`.
_set_skills="${_tmpdir}/set_skills.txt"
_set_routed="${_tmpdir}/set_routed.txt"
_set_readme="${_tmpdir}/set_readme.txt"

sed "s/${_tab}.*//" -- "${_skills_tsv}" | sort > "${_set_skills}"
sed "s/${_tab}.*//" -- "${_routed_skills_tsv}" | sort > "${_set_routed}"
sed "s/${_tab}.*//" -- "${_readme_skills_tsv}" | sort > "${_set_readme}"

if
    ! cmp -s "${_set_skills}" "${_set_routed}"
then
    _add_error "skills/ vs .agents/routes/ skill set mismatch"
fi

if
    ! cmp -s "${_set_skills}" "${_set_readme}"
then
    _add_error "skills/ vs README.md skill set mismatch"
fi

# END Step 5: Validate 1-to-1 sync across `AGENTS.md`, `.agents/routes/*.md`, `skills/`, and `README.md`.

# BEGIN Step 6: Template-rewrite dry-run test using `.github/workflows/init-template.yml`.

_init_wf="${_root}/.github/workflows/init-template.yml"

if
    test -f "${_init_wf}"
then
    _py_script="${_tmpdir}/init_rewrite.py"
    sed -n \
        "
            /python3 - <<'PY'/,/^[ ]*PY[ ]*$/ \
            {
                /python3 - <<'PY'/d;
                /^[ ]*PY[ ]*$/d;
                s/^                  //;
                p;
            }
        " \
        -- "${_init_wf}" > "${_py_script}"

    if
        ! test -s "${_py_script}"
    then
        _add_error "init-template.yml: could not locate inline python rewrite script"
    elif
        command -v python3 > /dev/null 2>&1
    then
        _dry_dst="${_tmpdir}/dry_repo"
        mkdir -p -- "${_dry_dst}"
        cp -R -- "${_root}/AGENTS.md" "${_root}/README.md" "${_root}/skills" "${_dry_dst}/"

        if
            ! (
                cd -- "${_dry_dst}" \
                && NEW_REPO="example-owner/example-skills" NEW_BRANCH="main" python3 "${_py_script}"
            )
        then
            _add_error "init-template.yml dry-run failed"
        else
            if
                test -n "${_agents_slug}" \
                && test -n "$(sed -n "/$(printf "%s" "${_agents_slug}" | sed "s/\//\\\\\//g")/p" -- "${_dry_dst}/README.md")"
            then
                _add_error "init-template dry-run: stale '${_agents_slug}' remains in README.md"
            fi

            if
                test -z "$(sed -n "/example-owner\/example-skills/p" -- "${_dry_dst}/README.md")"
            then
                _add_error "init-template dry-run: README.md was not rewritten"
            fi

            if
                test -z "$(sed -n "/https:\/\/github\.com\/example-owner\/example-skills/p" -- "${_dry_dst}/AGENTS.md")" \
                || test -z "$(sed -n "/on branch \`main\`/p" -- "${_dry_dst}/AGENTS.md")"
            then
                _add_error "init-template dry-run: AGENTS.md was not rewritten properly"
            fi

            while
                IFS="${_tab}" read -r _folder _sid _rel _is_tp _ub_count
            do
                if
                    test "${_is_tp}" = "true"
                then
                    if
                        ! cmp -s "${_root}/${_rel}" "${_dry_dst}/${_rel}"
                    then
                        _add_error "init-template dry-run: third-party skill '${_folder}' was modified"
                    fi
                else
                    _orig_fm="${_tmpdir}/dry_orig_fm.yml"
                    _new_fm="${_tmpdir}/dry_new_fm.yml"
                    _new_body="${_tmpdir}/dry_new_body.md"
                    sed -n "2,/^---$/p" -- "${_root}/${_rel}" > "${_orig_fm}"
                    sed -n "2,/^---$/p" -- "${_dry_dst}/${_rel}" > "${_new_fm}"
                    sed "1,/^---$/d" -- "${_dry_dst}/${_rel}" | sed "1,/^---$/d" > "${_new_body}"

                    if
                        ! cmp -s "${_orig_fm}" "${_new_fm}"
                    then
                        _add_error "init-template dry-run: frontmatter attribution changed in '${_folder}'"
                    fi

                    if
                        test -n "${_expected_raw_base}"
                    then
                        _esc_raw="$(printf "%s" "${_expected_raw_base}/" | sed "s/\//\\\\\//g; s/\./\\\\./g")"

                        if
                            test -n "$(sed -n "/${_esc_raw}/p" -- "${_new_body}")"
                        then
                            _add_error "init-template dry-run: stale fallback raw URL remains in '${_folder}'"
                        fi
                    fi
                fi
            done \
            < "${_skills_tsv}"
        fi
    else
        printf "%s\n" "${_t_f_yellow}Warning:${_t_reset} \`python3\` not installed; skipped \`init-template.yml\` dry-run execution." 1>&2
    fi
fi

# END Step 6: Template-rewrite dry-run test using `.github/workflows/init-template.yml`.

# BEGIN Step 7: Syntax-check bundled scripts (`.sh` and `.py`).

_is_has_shellcheck="false"

if
    command -v shellcheck > /dev/null 2>&1
then
    _is_has_shellcheck="true"
fi

_sh_files="${_tmpdir}/sh_files.txt"
_py_files="${_tmpdir}/py_files.txt"
: > "${_sh_files}"
: > "${_py_files}"

for \
    _sdir in "${_root}/skills" "${_root}/.github"
do
    if
        test -d "${_sdir}"
    then
        find "${_sdir}" -type f -name "*.sh" >> "${_sh_files}"
        find "${_sdir}" -type f -name "*.py" >> "${_py_files}"
    fi
done

while
    IFS="" read -r _sh_f \
    || test -n "${_sh_f}"
do
    if
        test -z "${_sh_f}"
    then
        continue
    fi

    _sh_rel="${_sh_f#"${_root}/"}"

    if
        ! sh -n "${_sh_f}" 2> "${_tmpdir}/sh_err.txt"
    then
        _add_error "POSIX sh syntax error in ${_sh_rel}: $(_collapse_ws "$(cat -- "${_tmpdir}/sh_err.txt")")"
    fi

    if
        test "${_is_has_shellcheck}" = "true"
    then
        if
            ! shellcheck -s sh "${_sh_f}" > "${_tmpdir}/sc_err.txt" 2>&1
        then
            _add_error "shellcheck failed for ${_sh_rel}: $(_collapse_ws "$(sed -n "1,8p" -- "${_tmpdir}/sc_err.txt")")"
        fi
    fi
done \
< "${_sh_files}"

if
    test -s "${_py_files}" \
    && command -v python3 > /dev/null 2>&1
then
    while
        IFS="" read -r _py_f \
        || test -n "${_py_f}"
    do
        if
            test -z "${_py_f}"
        then
            continue
        fi

        _py_rel="${_py_f#"${_root}/"}"

        if
            ! python3 -c "import pathlib, sys; compile(pathlib.Path(sys.argv[1]).read_text(encoding='utf-8'), sys.argv[1], 'exec')" "${_py_f}" 2> "${_tmpdir}/py_err.txt"
        then
            _add_error "Python syntax error in ${_py_rel}: $(_collapse_ws "$(cat -- "${_tmpdir}/py_err.txt")")"
        fi
    done \
    < "${_py_files}"
fi

# END Step 7: Syntax-check bundled scripts (`.sh` and `.py`).

# BEGIN Step 8: Frontmatter routing workflow checks.

# Run the generated-file check, which also covers the generated descriptions,
# the generated route tables, `disable-model-invocation`, and the manual-only
# body line.
if
    test -f "${_root}/script/sync-descriptions"
then
    if
        ! _sync_out="$(sh "${_root}/script/sync-descriptions" --check 2>&1)"
    then
        _add_error "script/sync-descriptions --check failed: $(_collapse_ws "${_sync_out}")"
    fi
else
    _add_error "script/sync-descriptions is missing"
fi

for \
    _req_script in script/setup script/sync-descriptions .githooks/pre-commit
do
    if
        ! test -f "${_root}/${_req_script}"
    then
        _add_error "${_req_script} is missing"
    elif
        ! test -x "${_root}/${_req_script}"
    then
        _add_error "${_req_script} is not executable"
    elif
        test "$(sed -n "1p" -- "${_root}/${_req_script}")" != "#!/bin/sh"
    then
        _add_error "${_req_script} does not start with #!/bin/sh"
    fi
done

if
    test -e "${_root}/scripts/setup.sh" \
    || test -e "${_root}/scripts/sync-descriptions.sh"
then
    _add_error "old scripts/*.sh copies exist; use script/setup and script/sync-descriptions"
fi

# Reject stale references to the old script paths.
_stale_refs=""

for \
    _tracked in $(git -C "${_root}" ls-files)
do
    if
        test "${_tracked}" = ".github/scripts/test-skills.sh" \
        || ! test -f "${_root}/${_tracked}"
    then
        continue
    fi

    if
        test -n "$(sed -n "/scripts\/sync-descriptions\.sh/p; /scripts\/setup\.sh/p" -- "${_root}/${_tracked}")"
    then
        _stale_refs="${_stale_refs} ${_tracked}"
    fi
done

if
    test -n "${_stale_refs}"
then
    _add_error "stale references to scripts/*.sh: $(_collapse_ws "${_stale_refs}")"
fi

# Validate frontmatter YAML with a real parser.
if
    command -v gh > /dev/null 2>&1 \
    && gh skill --help > /dev/null 2>&1
then
    _gh_out="$(cd -- "${_root}" && gh skill publish --dry-run . 2>&1 || :)"
    printf "%s\n" "${_gh_out}" > "${_tmpdir}/gh_lint.txt"
    sed -n "s/^error[[:space:]]/error /p" "${_tmpdir}/gh_lint.txt" > "${_tmpdir}/gh_errors.txt"

    if
        test -s "${_tmpdir}/gh_errors.txt"
    then
        while
            IFS="" read -r _gh_err \
            || test -n "${_gh_err}"
        do
            _add_error "gh skill publish --dry-run: ${_gh_err}"
        done \
        < "${_tmpdir}/gh_errors.txt"
    fi
elif
    command -v python3 > /dev/null 2>&1 \
    && python3 -c "import yaml" > /dev/null 2>&1
then
    for \
        _skill_md in "${_root}"/skills/*/SKILL.md
    do
        if
            ! python3 -c "import sys, yaml
text = open(sys.argv[1], encoding='utf-8').read()
parts = text.split('\n---\n', 1)
if not text.startswith('---\n') or len(parts) != 2:
    raise SystemExit('missing frontmatter')
data = yaml.safe_load(parts[0][4:])
if not isinstance(data, dict):
    raise SystemExit('frontmatter is not a mapping')
" "${_skill_md}" 2> "${_tmpdir}/yaml_err.txt"
        then
            _add_error "${_skill_md#"${_root}/"}: invalid frontmatter YAML: $(_collapse_ws "$(cat -- "${_tmpdir}/yaml_err.txt")")"
        fi
    done
else
    _add_error "no YAML parser available: install gh with gh skill, or python3 with PyYAML"
fi

# Third-party caveman-family copies must declare their modifications.
for \
    _tp in caveman ultracave megacave
do
    _notice="${_root}/skills/${_tp}/NOTICE"

    if
        ! test -f "${_notice}"
    then
        _add_error "skills/${_tp}/NOTICE is missing"
    else
        if
            test -z "$(sed -n "/modified copy of skills\/${_tp}/p" -- "${_notice}")" \
            || test -z "$(sed -n "/^Modified by /p" -- "${_notice}")"
        then
            _add_error "skills/${_tp}/NOTICE must state that the copy is modified and describe the changes"
        fi

        if
            test -n "$(sed -n "/unmodified copy/p" -- "${_notice}")"
        then
            _add_error "skills/${_tp}/NOTICE still claims to be an unmodified copy"
        fi
    fi

    if
        ! test -f "${_root}/skills/${_tp}/LICENSE"
    then
        _add_error "skills/${_tp}/LICENSE is missing"
    fi
done

if
    test -n "$(sed -n "/Third-party skills are unmodified/p" -- "${_root}/README.md")"
then
    _add_error "README.md still describes third-party skills as unmodified copies"
fi

# END Step 8: Frontmatter routing workflow checks.

# BEGIN Report results.

_tp_count="$((_skill_count - _orig_count))"
printf "%s\n" \
    "Checked ${_skill_count} skills (${_orig_count} original, ${_tp_count} third-party), ${_route_count} route tables, AGENTS.md, README.md, workflows, scripts, and template rewrite."

if
    test -s "${_errors_file}"
then
    printf "%s\n" "${_t_f_red}Error:${_t_reset} Validation errors:" 1>&2

    while
        IFS="" read -r _err \
        || test -n "${_err}"
    do
        printf "%s\n" "${_indent}- ${_err}" 1>&2
    done \
    < "${_errors_file}"

    exit 1
fi

printf "%s\n" "${_t_f_green}All repository validation checks passed.${_t_reset}"

# END Report results.
