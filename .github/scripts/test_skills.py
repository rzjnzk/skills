#!/usr/bin/env python3
"""Validate skills frontmatter, UUIDs, references, routing, copyright, scripts, and template rewrites."""

import datetime
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile
import uuid

try:
    import yaml as _pyyaml
except ImportError:
    _pyyaml = None


PORTABLE_KEYS = {"name", "description", "license", "compatibility", "allowed-tools", "metadata"}
EXPECTED_METADATA_ORDER = ["id", "source", "author", "author-url", "copyright"]
EXPECTED_ROUTE_HEADERS = [
    "skill_name",
    "metadata.id",
    "relative_path",
    "purpose",
    "trigger_condition",
    "activation",
]
VALID_ACTIVATIONS = {"auto", "ask", "manual"}
PLACEHOLDER_UUID = "00000000-0000-4000-8000-000000000000"
UUIDV4_RE = re.compile(
    r"\b[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}\b",
    re.IGNORECASE,
)
SKILL_NAME_RE = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")
RESOLUTION_RULE = (
    "Resolve referenced skills locally first—checking installed skills, then "
    "sibling `skills/<name>/SKILL.md`—and confirm `metadata.id` matches; "
    "fetch the fallback URL only if missing locally or the ID mismatches. "
    "Track loaded `metadata.id` values in context and never re-read an "
    "already loaded skill; simply note and apply it at each subsequent "
    "reference."
)


def parse_yaml(text, label):
    if _pyyaml is not None:
        return _pyyaml.safe_load(text)
    res = subprocess.run(
        ["ruby", "-ryaml", "-rjson", "-e", "puts JSON.generate(YAML.safe_load(STDIN.read))"],
        input=text,
        text=True,
        capture_output=True,
        check=False,
    )
    if res.returncode != 0:
        raise ValueError(f"{label}: YAML parse error: {res.stderr.strip()}")
    return json.loads(res.stdout)


def normalise_repo_url(url):
    url = url.strip().rstrip("/")
    if url.startswith("git@") and ":" in url:
        host, path = url[4:].split(":", 1)
        url = f"https://{host}/{path}"
    if url.endswith(".git"):
        url = url[:-4]
    return url.lower()


def detect_repo_url(root, agents_text):
    server = os.environ.get("GITHUB_SERVER_URL", "").strip()
    repo = os.environ.get("GITHUB_REPOSITORY", "").strip()
    if server and repo:
        return normalise_repo_url(f"{server}/{repo}")

    res = subprocess.run(
        ["git", "-C", str(root), "remote", "get-url", "origin"],
        text=True,
        capture_output=True,
        check=False,
    )
    if res.returncode == 0 and res.stdout.strip():
        return normalise_repo_url(res.stdout.strip())

    match = re.search(r"https://[^\s)>\]]+", agents_text)
    if match:
        return normalise_repo_url(match.group(0))
    return ""


def detect_agents_raw_base(agents_text):
    repo_match = re.search(r"https://github\.com/([A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+)", agents_text)
    branch_match = re.search(r"on branch `([^`]+)`", agents_text)
    if repo_match and branch_match:
        return (
            repo_match.group(1),
            branch_match.group(1),
            f"https://raw.githubusercontent.com/{repo_match.group(1)}/{branch_match.group(1)}",
        )
    return ("", "", "")


def check_four_space_yaml(yaml_text, label, errors):
    for lineno, line in enumerate(yaml_text.splitlines(), 1):
        if not line.strip() or line.lstrip().startswith("#"):
            continue
        indent = len(line) - len(line.lstrip(" "))
        if "\t" in line[: indent + 1]:
            errors.append(f"{label}: YAML line {lineno} uses tabs instead of 4-space indentation")
        elif indent % 4 != 0:
            errors.append(f"{label}: YAML line {lineno} uses {indent}-space indentation (expected multiple of 4)")


def parse_copyright_years(copyright_text):
    match = re.search(r"\b(\d{4})(?:[\u2013-](\d{4}))?\b", copyright_text)
    if not match:
        return None
    start_year = int(match.group(1))
    end_year = int(match.group(2)) if match.group(2) else start_year
    return (start_year, end_year)


def get_changed_skill_dirs(root):
    changed = set()
    event_name = os.environ.get("EVENT_NAME", "")
    before_sha = os.environ.get("BEFORE_SHA", "")
    base_ref = os.environ.get("BASE_REF", "")

    def collect_paths(cmd):
        res = subprocess.run(cmd, cwd=root, text=True, capture_output=True, check=False)
        if res.returncode != 0:
            return
        for line in res.stdout.splitlines():
            path = line.strip()
            parts = pathlib.Path(path).parts
            if len(parts) >= 2 and parts[0] == "skills":
                changed.add(parts[1])

    if event_name == "pull_request" and base_ref:
        collect_paths(["git", "diff", "--name-only", f"origin/{base_ref}...HEAD"])
    elif event_name == "push" and before_sha and before_sha != "0" * 40:
        collect_paths(["git", "diff", "--name-only", f"{before_sha}..HEAD"])
    else:
        # Local run: check staged, unstaged, and untracked files first.
        collect_paths(["git", "diff", "--name-only", "HEAD"])
        collect_paths(["git", "ls-files", "--others", "--exclude-standard", "skills"])
        if not changed:
            collect_paths(["git", "diff", "--name-only", "HEAD~1..HEAD"])

    return changed


def get_latest_git_year(root, skill_dir):
    res = subprocess.run(
        ["git", "-C", str(root), "log", "-1", "--format=%ad", "--date=format:%Y", "--", str(skill_dir)],
        text=True,
        capture_output=True,
        check=False,
    )
    if res.returncode == 0 and res.stdout.strip().isdigit():
        return int(res.stdout.strip())
    return None


def main():
    root = pathlib.Path(__file__).resolve().parents[2]
    errors = []

    agents_path = root / "AGENTS.md"
    readme_path = root / "README.md"
    agents_text = agents_path.read_text(encoding="utf-8") if agents_path.exists() else ""
    readme_text = readme_path.read_text(encoding="utf-8") if readme_path.exists() else ""

    if not agents_text:
        errors.append("Missing or empty AGENTS.md at repository root")
    if not readme_text:
        errors.append("Missing or empty README.md at repository root")

    repo_url = detect_repo_url(root, agents_text)
    agents_slug, agents_branch, expected_raw_base = detect_agents_raw_base(agents_text)
    current_year = datetime.datetime.now(datetime.timezone.utc).year
    changed_skills = get_changed_skill_dirs(root)

    # 1. Validate GitHub Actions workflow YAML syntax and .agents/skills.json manifest.
    workflows_dir = root / ".github" / "workflows"
    if workflows_dir.exists():
        for wf in sorted(list(workflows_dir.glob("*.yml")) + list(workflows_dir.glob("*.yaml"))):
            try:
                parsed = parse_yaml(wf.read_text(encoding="utf-8"), str(wf.relative_to(root)))
                if not isinstance(parsed, dict) or "jobs" not in parsed:
                    errors.append(f"{wf.relative_to(root)}: missing top-level 'jobs' mapping")
            except Exception as exc:
                errors.append(str(exc))

    skills_manifest = root / ".agents" / "skills.json"
    if skills_manifest.exists():
        try:
            manifest_data = json.loads(skills_manifest.read_text(encoding="utf-8"))
            entries = manifest_data.get("entries")
            if not isinstance(entries, list) or not entries:
                errors.append(".agents/skills.json: 'entries' must be a non-empty list")
            else:
                for entry in entries:
                    entry_path = entry.get("path") if isinstance(entry, dict) else None
                    if not isinstance(entry_path, str) or not (root / entry_path).is_dir():
                        errors.append(f".agents/skills.json: entry path '{entry_path}' is not an existing directory")
        except Exception as exc:
            errors.append(f".agents/skills.json: invalid JSON: {exc}")

    # 2. Parse README skills table (used to cross-check 1-to-1 sync and third-party status).
    readme_skills = {}
    for line in readme_text.splitlines():
        match = re.match(r"^\|\s*`([^`]+)`\s*\|\s*([^|]+?)\s*\|\s*([^|]+?)\s*\|$", line)
        if match:
            sname, source_col = match.group(1), match.group(2).strip()
            if sname in readme_skills:
                errors.append(f"README.md: duplicate skill row '{sname}'")
            readme_skills[sname] = source_col

    # 3. Validate every SKILL.md under skills/.
    skills = {}
    id_to_name = {}
    skill_mds = sorted((root / "skills").glob("*/SKILL.md"))
    if not skill_mds:
        errors.append("No skills found under skills/*/SKILL.md")

    for skill_md in skill_mds:
        rel = str(skill_md.relative_to(root))
        folder = skill_md.parent.name
        raw = skill_md.read_text(encoding="utf-8")
        parts = raw.split("---\n", 2)
        if len(parts) != 3 or parts[0] != "":
            errors.append(f"{rel}: missing valid YAML frontmatter delimited by '---'")
            continue

        fm_text, body = parts[1], parts[2]
        try:
            fm = parse_yaml(fm_text, rel)
        except Exception as exc:
            errors.append(str(exc))
            continue

        if not isinstance(fm, dict):
            errors.append(f"{rel}: frontmatter is not a YAML mapping")
            continue

        name = fm.get("name")
        if name != folder:
            errors.append(f"{rel}: frontmatter name '{name}' does not match directory '{folder}'")
        if not isinstance(name, str) or not SKILL_NAME_RE.fullmatch(name) or len(name) > 64:
            errors.append(f"{rel}: invalid skill name '{name}'")

        desc = str(fm.get("description", "")).strip()
        if not (1 <= len(desc) <= 1024):
            errors.append(f"{rel}: description length {len(desc)} outside 1..1024")

        if "allowed-tools" in fm and not isinstance(fm["allowed-tools"], str):
            errors.append(f"{rel}: allowed-tools must be a string, not {type(fm['allowed-tools']).__name__}")

        if "compatibility" in fm:
            comp_str = " ".join(str(fm["compatibility"]).split())
            if not (1 <= len(comp_str) <= 500):
                errors.append(f"{rel}: compatibility length {len(comp_str)} outside 1..500")

        is_third_party = (skill_md.parent / "NOTICE").exists() or (skill_md.parent / "LICENSE").exists()
        if folder in readme_skills:
            readme_is_tp = readme_skills[folder] != "Original"
            if is_third_party != readme_is_tp:
                errors.append(
                    f"{rel}: third-party status mismatch between folder NOTICE/LICENSE ({is_third_party}) "
                    f"and README.md Source column ('{readme_skills[folder]}')"
                )

        if is_third_party:
            skills[folder] = {
                "id": "none",
                "path": f"skills/{folder}/SKILL.md",
                "third_party": True,
                "body": body,
                "use_blocks": [],
            }
            continue

        # Original skill strict checks.
        extra_keys = set(fm.keys()) - PORTABLE_KEYS
        if extra_keys:
            errors.append(f"{rel}: non-portable frontmatter keys: {sorted(extra_keys)}")

        check_four_space_yaml(fm_text, rel, errors)

        meta = fm.get("metadata")
        if not isinstance(meta, dict):
            errors.append(f"{rel}: missing 'metadata' mapping")
            continue

        if list(meta.keys()) != EXPECTED_METADATA_ORDER:
            errors.append(f"{rel}: metadata key order {list(meta.keys())} != {EXPECTED_METADATA_ORDER}")

        for key in EXPECTED_METADATA_ORDER:
            val = meta.get(key)
            if not isinstance(val, str) or not val.strip():
                errors.append(f"{rel}: metadata.{key} must be a non-empty string")

        sid = str(meta.get("id", ""))
        try:
            parsed_uuid = uuid.UUID(sid)
            if parsed_uuid.version != 4 or str(parsed_uuid) != sid:
                errors.append(f"{rel}: metadata.id '{sid}' is not canonical lowercase UUIDv4")
        except Exception:
            errors.append(f"{rel}: metadata.id '{sid}' is not a valid UUID")

        if sid in id_to_name:
            errors.append(f"{rel}: duplicate metadata.id '{sid}' (already used by '{id_to_name[sid]}')")
        else:
            id_to_name[sid] = folder

        # Verify body headers directly under # Title.
        non_empty = [line for line in body.splitlines() if line.strip()]
        if len(non_empty) < 2 or not non_empty[0].startswith("# "):
            errors.append(f"{rel}: missing '# Title' heading at top of body")
        elif non_empty[1] != f"`metadata.id`: `{sid}`":
            errors.append(f"{rel}: body line 2 must be '`metadata.id`: `{sid}`', got '{non_empty[1]}'")

        if "compatibility" in fm:
            comp_norm = " ".join(str(fm["compatibility"]).split())
            if len(non_empty) < 3 or non_empty[2] != f"`compatibility`: {comp_norm}":
                got = non_empty[2] if len(non_empty) >= 3 else "<missing>"
                errors.append(f"{rel}: body line 3 must be '`compatibility`: {comp_norm}', got '{got}'")
        else:
            if len(non_empty) >= 3 and non_empty[2].startswith("`compatibility`:"):
                errors.append(f"{rel}: body declares '`compatibility`:' header without frontmatter compatibility")

        # Copyright presence and modified-year check for skills owned by this repository.
        copyright_text = str(meta.get("copyright", ""))
        years = parse_copyright_years(copyright_text)
        if years is None:
            errors.append(f"{rel}: metadata.copyright '{copyright_text}' is missing a 4-digit year")
        else:
            start_yr, end_yr = years
            if end_yr < start_yr:
                errors.append(f"{rel}: metadata.copyright has invalid year range {start_yr}..{end_yr}")
            source_url = normalise_repo_url(str(meta.get("source", "")))
            if repo_url and source_url == repo_url:
                if folder in changed_skills:
                    if end_yr != current_year:
                        errors.append(
                            f"{rel}: skill is new or modified in {current_year} and metadata.source matches "
                            f"{repo_url}, but metadata.copyright end year is {end_yr} (expected {current_year})"
                        )
                else:
                    git_yr = get_latest_git_year(root, skill_md.parent)
                    if git_yr and end_yr < git_yr:
                        errors.append(
                            f"{rel}: metadata.source matches {repo_url} and last git modification year is "
                            f"{git_yr}, but metadata.copyright end year is {end_yr}"
                        )

        # Extract Use skill: YAML blocks.
        use_blocks = re.findall(r"Use skill:\n\n```yaml\n(.*?)\n```", body, re.S)
        if use_blocks and folder != "modular-skills":
            if RESOLUTION_RULE not in body:
                errors.append(f"{rel}: uses other skills but is missing the exact 2-line resolution rule")

        skills[folder] = {
            "id": sid,
            "path": f"skills/{folder}/SKILL.md",
            "third_party": False,
            "body": body,
            "use_blocks": use_blocks,
        }

    # 4. Validate all Use skill: YAML blocks and cross-location UUID-to-name consistency.
    for folder, info in skills.items():
        if info["third_party"]:
            continue
        rel = info["path"]

        for idx, block in enumerate(info["use_blocks"], 1):
            label = f"{rel} Use skill block #{idx}"
            check_four_space_yaml(block, label, errors)
            try:
                ref = parse_yaml(block, label)
            except Exception as exc:
                errors.append(str(exc))
                continue

            if not isinstance(ref, dict):
                errors.append(f"{label}: expected YAML mapping")
                continue

            ref_skill = ref.get("skill")
            ref_id = ref.get("metadata.id")
            ref_fb = ref.get("fallback")

            if folder == "modular-skills" and ref_id == PLACEHOLDER_UUID:
                continue

            for req in ("skill", "metadata.id", "fallback"):
                if not isinstance(ref.get(req), str) or not ref.get(req).strip():
                    errors.append(f"{label}: missing required field '{req}'")

            if isinstance(ref_id, str):
                try:
                    pu = uuid.UUID(ref_id)
                    if pu.version != 4 or str(pu) != ref_id:
                        errors.append(f"{label}: metadata.id '{ref_id}' is not canonical lowercase UUIDv4")
                except Exception:
                    errors.append(f"{label}: metadata.id '{ref_id}' is not a valid UUID")

            same_repo_ref = (
                ref_id in id_to_name
                or ref_skill in skills
                or (expected_raw_base and isinstance(ref_fb, str) and ref_fb.startswith(expected_raw_base + "/"))
            )
            if same_repo_ref:
                if ref_id not in id_to_name:
                    errors.append(f"{label}: metadata.id '{ref_id}' does not match any skill in this repository")
                else:
                    canonical_name = id_to_name[ref_id]
                    if ref_skill != canonical_name:
                        errors.append(
                            f"{label}: skill name mismatch for id '{ref_id}': "
                            f"referenced '{ref_skill}' != canonical '{canonical_name}'"
                        )
                    if expected_raw_base:
                        expected_fb = f"{expected_raw_base}/skills/{canonical_name}/SKILL.md"
                        if ref_fb != expected_fb:
                            errors.append(f"{label}: fallback '{ref_fb}' != expected '{expected_fb}'")

        # Also check every raw UUIDv4 appearing anywhere in this skill's body outside modular-skills examples.
        if folder != "modular-skills":
            allowed_ids = {info["id"]}
            for block in info["use_blocks"]:
                try:
                    ref = parse_yaml(block, rel)
                    if isinstance(ref, dict) and isinstance(ref.get("metadata.id"), str):
                        allowed_ids.add(ref["metadata.id"])
                except Exception:
                    pass
            for found_uuid in set(UUIDV4_RE.findall(info["body"])):
                if found_uuid in id_to_name and found_uuid not in allowed_ids:
                    errors.append(
                        f"{rel}: references known skill UUID '{found_uuid}' ({id_to_name[found_uuid]}) "
                        f"outside its own header or a canonical 'Use skill:' block"
                    )

    # 5. Validate 1-to-1 sync across AGENTS.md, .agents/routes/*.md, skills/, and README.md.
    route_table_paths = []
    for line in agents_text.splitlines():
        match = re.match(r"^\|\s*`([^`]+)`\s*\|\s*`(\.agents/routes/[^`]+\.md)`\s*\|", line)
        if match:
            route_table_paths.append(match.group(2))

    actual_routes = sorted(f".agents/routes/{p.name}" for p in (root / ".agents" / "routes").glob("*.md"))
    if sorted(route_table_paths) != actual_routes:
        errors.append(
            f"AGENTS.md route table mismatch: listed={sorted(route_table_paths)} actual={actual_routes}"
        )

    routed_skills = {}
    routed_ids = {}
    for rp in actual_routes:
        rtxt = (root / rp).read_text(encoding="utf-8")
        table_lines = [line for line in rtxt.splitlines() if line.startswith("|")]
        if len(table_lines) < 3:
            errors.append(f"{rp}: missing routing markdown table")
            continue
        headers = [col.strip() for col in table_lines[0].strip("|").split("|")]
        if headers != EXPECTED_ROUTE_HEADERS:
            errors.append(f"{rp}: headers {headers} != {EXPECTED_ROUTE_HEADERS}")
            continue

        row_uuids = set()
        for row in table_lines[2:]:
            cols = [col.strip().strip("`") for col in row.strip("|").split("|")]
            if len(cols) != len(EXPECTED_ROUTE_HEADERS):
                errors.append(f"{rp}: malformed table row: {row}")
                continue
            sname, sid, rpath, purpose, trig, act = cols
            if sname in routed_skills:
                errors.append(f"{rp}: duplicate routed skill '{sname}'")
            routed_skills[sname] = (sid, rpath, act)

            if sid != "none":
                row_uuids.add(sid)
                if sid in routed_ids:
                    errors.append(f"{rp}: duplicate metadata.id '{sid}' in routing tables")
                routed_ids[sid] = sname
                if sid not in id_to_name:
                    errors.append(f"{rp}: routed metadata.id '{sid}' does not match any skill in skills/")
                elif id_to_name[sid] != sname:
                    errors.append(
                        f"{rp}: skill name mismatch for id '{sid}': "
                        f"route has '{sname}' != canonical '{id_to_name[sid]}'"
                    )

            if sname not in skills:
                errors.append(f"{rp}: routes unknown skill '{sname}'")
            else:
                if sid != skills[sname]["id"]:
                    errors.append(f"{rp}: id mismatch for '{sname}': '{sid}' != '{skills[sname]['id']}'")
                if rpath != skills[sname]["path"]:
                    errors.append(f"{rp}: relative_path mismatch for '{sname}': '{rpath}' != '{skills[sname]['path']}'")

            if not purpose or not trig:
                errors.append(f"{rp}: empty purpose or trigger_condition for '{sname}'")
            if act not in VALID_ACTIVATIONS:
                errors.append(f"{rp}: invalid activation '{act}' for '{sname}'")

        # Ensure no stray UUIDs outside validated table rows.
        stray = set(UUIDV4_RE.findall(rtxt)) - row_uuids
        if stray:
            errors.append(f"{rp}: unexpected UUIDs outside validated rows: {sorted(stray)}")

    skill_set = set(skills.keys())
    if set(routed_skills.keys()) != skill_set:
        errors.append(
            f"skills/ vs .agents/routes/ mismatch: missing={sorted(skill_set - set(routed_skills))}, "
            f"extra={sorted(set(routed_skills) - skill_set)}"
        )

    if set(readme_skills.keys()) != skill_set:
        errors.append(
            f"skills/ vs README.md mismatch: missing={sorted(skill_set - set(readme_skills))}, "
            f"extra={sorted(set(readme_skills) - skill_set)}"
        )

    # 6. Template-rewrite dry-run test using .github/workflows/init-template.yml.
    init_wf_path = root / ".github" / "workflows" / "init-template.yml"
    if init_wf_path.exists():
        try:
            init_wf = parse_yaml(init_wf_path.read_text(encoding="utf-8"), str(init_wf_path.relative_to(root)))
            steps = init_wf["jobs"]["rewrite-links"]["steps"]
            py_step = next(s["run"] for s in steps if "python3 - <<'PY'" in s.get("run", ""))
            py_match = re.search(r"python3 - <<'PY'\n(.*?)\nPY", py_step, re.S)
            if not py_match:
                errors.append("init-template.yml: could not locate inline python rewrite script")
            else:
                script = py_match.group(1)
                with tempfile.TemporaryDirectory() as tmp:
                    dst = pathlib.Path(tmp) / "repo"
                    shutil.copytree(root, dst, ignore=shutil.ignore_patterns(".git"))
                    env = dict(os.environ)
                    env["NEW_REPO"] = "example-owner/example-skills"
                    env["NEW_BRANCH"] = "main"
                    res = subprocess.run(["python3", "-c", script], cwd=dst, env=env, capture_output=True, text=True)
                    if res.returncode != 0:
                        errors.append(f"init-template.yml dry-run failed: {res.stderr.strip()}")
                    else:
                        new_readme = (dst / "README.md").read_text(encoding="utf-8")
                        new_agents = (dst / "AGENTS.md").read_text(encoding="utf-8")
                        if agents_slug and agents_slug in new_readme:
                            errors.append(f"init-template dry-run: stale '{agents_slug}' remains in README.md")
                        if "example-owner/example-skills" not in new_readme:
                            errors.append("init-template dry-run: README.md was not rewritten")
                        if "https://github.com/example-owner/example-skills" not in new_agents or "on branch `main`" not in new_agents:
                            errors.append("init-template dry-run: AGENTS.md was not rewritten properly")

                        for folder, info in skills.items():
                            orig_raw = (root / info["path"]).read_text(encoding="utf-8")
                            new_raw = (dst / info["path"]).read_text(encoding="utf-8")
                            if info["third_party"]:
                                if new_raw != orig_raw:
                                    errors.append(f"init-template dry-run: third-party skill '{folder}' was modified")
                            else:
                                orig_fm = orig_raw.split("---\n", 2)[1]
                                new_fm = new_raw.split("---\n", 2)[1]
                                if new_fm != orig_fm:
                                    errors.append(f"init-template dry-run: frontmatter attribution changed in '{folder}'")
                                new_body = new_raw.split("---\n", 2)[2]
                                if expected_raw_base and f"{expected_raw_base}/" in new_body:
                                    errors.append(f"init-template dry-run: stale fallback raw URL remains in '{folder}'")
        except Exception as exc:
            errors.append(f"init-template.yml dry-run error: {exc}")

    # 7. Syntax-check bundled scripts (.py and .sh).
    has_shellcheck = shutil.which("shellcheck") is not None
    for search_dir in (root / "skills", root / ".github"):
        if not search_dir.exists():
            continue
        for py_file in sorted(search_dir.rglob("*.py")):
            try:
                compile(py_file.read_text(encoding="utf-8"), str(py_file), "exec")
            except SyntaxError as exc:
                errors.append(f"Python syntax error in {py_file.relative_to(root)}: {exc}")
        for sh_file in sorted(search_dir.rglob("*.sh")):
            rel_sh = sh_file.relative_to(root)
            res = subprocess.run(["sh", "-n", str(sh_file)], capture_output=True, text=True, check=False)
            if res.returncode != 0:
                errors.append(f"POSIX sh syntax error in {rel_sh}: {res.stderr.strip()}")
            if has_shellcheck:
                sc = subprocess.run(["shellcheck", "-s", "sh", str(sh_file)], capture_output=True, text=True, check=False)
                if sc.returncode != 0:
                    errors.append(f"shellcheck failed for {rel_sh}:\n{sc.stdout.strip()}")

    print(
        f"Checked {len(skills)} skills ({len(id_to_name)} original, "
        f"{len(skills) - len(id_to_name)} third-party), {len(actual_routes)} route tables, "
        f"AGENTS.md, README.md, workflows, scripts, and template rewrite."
    )
    if errors:
        print("Validation errors:")
        for err in errors:
            print(f" - {err}")
        return 1
    print("All repository validation checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
