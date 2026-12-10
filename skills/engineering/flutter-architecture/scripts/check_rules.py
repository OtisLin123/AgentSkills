#!/usr/bin/env python3
"""Checker for the (script) rules in ARCHITECTURE.md.

Usage:
    python3 check_rules.py <flutter_project_root> [--json] [--run-flutter]

Prints one line per rule: PASS / FAIL / N/A, followed by evidence lines
(`path:line: snippet`) for failures. `--run-flutter` also runs `flutter analyze`
and `flutter test`. Exit code 1 when anything fails.

Only a few rules are scripted: the ones decidable from imports and source text
that are costly when broken. Everything else is a (judge) rule, checked by a
reader against the reference app. The checks are heuristics over source text
with comments and string contents stripped; a false positive is reported with
evidence so a reader can dismiss it.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

# Flutter / Dart classes whose names end in Controller but are not
# architecture Controllers.
FRAMEWORK_CONTROLLERS = {
    "TextEditingController", "AnimationController", "ScrollController",
    "TabController", "PageController", "StreamController", "VideoPlayerController",
    "SearchController", "MenuController", "OverlayPortalController",
    "UndoHistoryController", "WidgetStatesController", "DraggableScrollableController",
    "ExpansionTileController", "CarouselController", "TransformationController",
    "RestorableTextEditingController", "FixedExtentScrollController",
    "TrackingScrollController", "MaterialStatesController",
}

RULES = [
    "R-DEP-1", "R-DEP-2", "R-LAYER-1", "R-VIEW-2", "R-PAGE-3",
    "R-LOCAL-1", "R-I18N-1", "R-I18N-2", "R-EITHER-1", "R-SEC-1",
]

# Calls whose string arguments are not user-visible text.
NON_TEXT_CALLS = r"Locale|Key|ValueKey|ObjectKey|GlobalKey|PageStorageKey|LabeledGlobalKey|FlutterError|Exception|StateError|ArgumentError|UnimplementedError|UnsupportedError|AssertionError|debugPrint|assert|log|pragma|Uri\.parse|RegExp|DateFormat"
# i18n keys are snake_case: `sample_edit_title`, `server_error`.
KEY_SHAPED = re.compile(r"^[a-z][a-z0-9]*(_[a-z0-9]+)+$")
WORDY = re.compile(r"[A-Za-z\u3040-\u30ff\u3400-\u9fff\uac00-\ud7af]")


@dataclass
class Result:
    rule: str
    status: str = "N/A"  # PASS | FAIL | N/A
    evidence: list[str] = field(default_factory=list)
    note: str = ""


# ---------------------------------------------------------------- source model

def strip_code(text: str) -> str:
    """Blank out comments and string contents, keeping line structure and quotes."""
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            j = n if j == -1 else j
            out.append(" " * (j - i))
            i = j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            j = n if j == -1 else j + 2
            out.append("".join(ch if ch == "\n" else " " for ch in text[i:j]))
            i = j
        elif c in "'\"":
            triple = text[i:i + 3] in ("'''", '"""')
            q = text[i:i + 3] if triple else c
            raw = i > 0 and text[i - 1] == "r"
            j = i + len(q)
            while j < n and not text.startswith(q, j):
                if text[j] == "\\" and not raw:
                    j += 1
                elif not triple and text[j] == "\n":
                    break
                j += 1
            j = min(n, j + len(q))
            body = text[i + len(q):max(i + len(q), j - len(q))]
            out.append(q + "".join(ch if ch == "\n" else " " for ch in body) + q)
            i = j
        else:
            out.append(c)
            i += 1
    return "".join(out)


def string_literals(text: str) -> list[tuple[int, str]]:
    """(start index, body) of every string literal outside comments."""
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith("//", i):
            j = text.find("\n", i)
            i = n if j == -1 else j
        elif text.startswith("/*", i):
            j = text.find("*/", i + 2)
            i = n if j == -1 else j + 2
        elif c in "'\"":
            triple = text[i:i + 3] in ("'''", '"""')
            q = text[i:i + 3] if triple else c
            raw = i > 0 and text[i - 1] == "r"
            j = i + len(q)
            while j < n and not text.startswith(q, j):
                if text[j] == "\\" and not raw:
                    j += 1
                elif not triple and text[j] == "\n":
                    break
                j += 1
            out.append((i, text[i + len(q):j]))
            i = min(n, j + len(q))
        else:
            i += 1
    return out


def call_spans(code: str, names: str) -> list[tuple[int, int]]:
    """(open, close) paren indexes of every call to one of `names`."""
    spans = []
    for m in re.finditer(rf"(?<!\w)(?:{names})\s*(?:<[^<>()]*>)?\s*\(", code):
        o = m.end() - 1
        depth = 0
        for k in range(o, len(code)):
            if code[k] == "(":
                depth += 1
            elif code[k] == ")":
                depth -= 1
                if depth == 0:
                    spans.append((o, k))
                    break
    return spans


class DartFile:
    def __init__(self, root: Path, path: Path):
        self.path = path
        self.rel = path.relative_to(root).as_posix()
        self.raw = path.read_text(encoding="utf-8", errors="replace")
        self.code = strip_code(self.raw)
        self.lines = self.code.splitlines()
        self.raw_lines = self.raw.splitlines()
        self.name = path.name

    def find(self, pattern: str, flags: int = 0) -> list[tuple[int, str]]:
        rx = re.compile(pattern, flags)
        hits = []
        for i, line in enumerate(self.lines, 1):
            if rx.search(line):
                hits.append((i, self.raw_lines[i - 1].strip() if i - 1 < len(self.raw_lines) else line.strip()))
        return hits

    def has(self, pattern: str, flags: int = 0) -> bool:
        return re.search(pattern, self.code, flags) is not None

    def ev(self, line: int, snippet: str) -> str:
        return f"{self.rel}:{line}: {snippet[:140]}"


def block_after(code: str, start: int) -> tuple[int, int]:
    """Return (open, close) indexes of the first {...} block at or after start."""
    o = code.find("{", start)
    if o == -1:
        return -1, -1
    depth = 0
    for k in range(o, len(code)):
        if code[k] == "{":
            depth += 1
        elif code[k] == "}":
            depth -= 1
            if depth == 0:
                return o, k
    return o, len(code)


def line_of(code: str, idx: int) -> int:
    return code.count("\n", 0, idx) + 1


# ---------------------------------------------------------------- project model

class Project:
    def __init__(self, root: Path):
        self.root = root
        pub = root / "pubspec.yaml"
        m = re.search(r"^name:\s*(\S+)", pub.read_text(), re.M) if pub.exists() else None
        self.package = m.group(1) if m else None
        self.lib = [DartFile(root, p) for p in sorted((root / "lib").rglob("*.dart"))] if (root / "lib").exists() else []
        self.test = [DartFile(root, p) for p in sorted((root / "test").rglob("*.dart"))] if (root / "test").exists() else []
        self.by_rel = {f.rel: f for f in self.lib}

    def files(self, pred) -> list[DartFile]:
        return [f for f in self.lib if pred(f)]

    def resolve_import(self, f: DartFile, uri: str) -> str | None:
        if self.package and uri.startswith(f"package:{self.package}/"):
            return "lib/" + uri[len(f"package:{self.package}/"):]
        if uri.startswith(("package:", "dart:")):
            return None
        target = (Path(f.rel).parent / uri)
        parts: list[str] = []
        for p in target.as_posix().split("/"):
            if p == "..":
                if parts:
                    parts.pop()
            elif p not in (".", ""):
                parts.append(p)
        return "/".join(parts)

    def imports(self, f: DartFile) -> list[tuple[int, str, str]]:
        out = []
        for i, line in enumerate(f.raw_lines, 1):
            m = re.match(r"\s*(?:import|export)\s+['\"]([^'\"]+)['\"]", line)
            if m:
                out.append((i, m.group(1), self.resolve_import(f, m.group(1)) or ""))
        return out


# role predicates
def is_feature(r): return r.startswith("lib/feature/")
def is_page_dir(r): return r.startswith("lib/page/")
def is_sheet_dir(r): return r.startswith("lib/sheet/")
def is_shell_dir(r): return is_page_dir(r) or is_sheet_dir(r)  # a Page or a bottom sheet
def is_view(f): return f.name.endswith("_view.dart")
def is_page_widget(f):
    return (is_page_dir(f.rel) and f.name.endswith("_page.dart")) or (is_sheet_dir(f.rel) and f.name.endswith("_sheet.dart"))
def is_controller(f): return f.name.endswith("_controller.dart") and (is_feature(f.rel) or is_shell_dir(f.rel))
def is_bloc(f): return f.name.endswith("_bloc.dart") and (is_feature(f.rel) or is_shell_dir(f.rel))
def is_repo_impl(rel):
    n = rel.rsplit("/", 1)[-1]
    return rel.startswith("lib/repository/") and "/" not in rel[len("lib/repository/"):] \
        and n.endswith("_repository.dart") and not n.startswith("i_")
def is_repo_iface(rel):
    n = rel.rsplit("/", 1)[-1]
    return rel.startswith("lib/repository/") and n.startswith("i_") and n.endswith("_repository.dart")


# ---------------------------------------------------------------- checks

ROUTER_FOR_PAGES = ("lib/router/app_navigator.dart", "lib/router/route_exit_listener.dart")


def dep_violation(src: str, tgt: str) -> str | None:
    """Why importing `tgt` from `src` breaks the dependency table, or None."""
    def under(*prefixes):
        return tgt.startswith(prefixes)

    # A bottom sheet shell imports like a Page; only Pages and the router
    # import sheets.
    if src.startswith(("lib/page/", "lib/sheet/")):
        kind = "page" if src.startswith("lib/page/") else "sheet"
        own = "/".join(src.split("/")[:3]) + "/"
        if tgt.startswith(own) or tgt in ROUTER_FOR_PAGES:
            return None
        if under("lib/page/"):
            return f"{kind} imports {'another ' if kind == 'page' else ''}page"
        if under("lib/sheet/"):
            if kind == "page":
                return None
            return "sheet imports another sheet"
        if under("lib/router/"):
            return f"{kind} imports router internals (only app_navigator / route_exit_listener)"
        if under("lib/feature/", "lib/domain/", "lib/app/", "lib/widget/", "lib/service/domain/"):
            return None
        return f"{kind} imports outside feature / domain / app / widget / service/domain"
    if under("lib/sheet/") and not src.startswith("lib/router/"):
        return "only pages and the router import lib/sheet/"
    if src.startswith("lib/router/"):
        if under("lib/router/", "lib/page/", "lib/sheet/", "lib/app/") or re.match(r"lib/feature/[^/]+/domain/model/", tgt):
            return None
        return "router imports something other than pages, sheets, app, or feature domain/model"
    if src.startswith("lib/feature/"):
        fa = src.split("/")[2]
        if under("lib/feature/"):
            if tgt.split("/")[2] != fa:
                return "feature imports another feature"
            sm = re.match(r"lib/feature/[^/]+/presentation/([^/]+)/", src)
            tm = re.match(r"lib/feature/[^/]+/presentation/([^/]+)/", tgt)
            if sm and tm and sm.group(1) != tm.group(1):
                return "module imports another module"
            return None
        if is_repo_iface(tgt) or under("lib/repository/domain/model/"):
            return None
        if under("lib/domain/", "lib/app/", "lib/widget/", "lib/service/domain/", "lib/service/api_failure.dart"):
            return None
        return "feature imports outside its feature / domain / repository interfaces / service errors / app / widget"
    if src.startswith("lib/widget/"):
        if under("lib/widget/", "lib/app/") or tgt == "lib/router/app_go_router.dart":
            return None
        return "widget imports outside widget / app / app_go_router"
    if src.startswith("lib/domain/"):
        if under("lib/feature/", "lib/page/"):
            return "lib/domain imports feature / page"
    if src.startswith("lib/repository/"):
        if under("lib/feature/", "lib/page/", "lib/domain/"):
            return "repository imports feature / page / domain"
    return None


def run_checks(p: Project) -> dict[str, Result]:
    R = {rid: Result(rid) for rid in RULES}

    def fail(rid, f, line, snip):
        R[rid].status = "FAIL"
        e = f.ev(line, snip)
        if e not in R[rid].evidence:
            R[rid].evidence.append(e)

    def applies(rid):
        if R[rid].status == "N/A":
            R[rid].status = "PASS"

    # ---- R-DEP-1 / R-DEP-2: the import table
    for f in p.lib:
        for line, uri, tgt in p.imports(f):
            if not tgt.startswith("lib/"):
                continue
            if f.rel.startswith(("lib/page/", "lib/sheet/", "lib/router/", "lib/feature/", "lib/widget/", "lib/domain/", "lib/repository/")):
                applies("R-DEP-1")
            why = dep_violation(f.rel, tgt)
            if why:
                fail("R-DEP-1", f, line, f"{why}: {uri}")
            if is_repo_impl(tgt):
                applies("R-DEP-2")
                if f.rel != "lib/app/app_dependencies.dart":
                    fail("R-DEP-2", f, line, f"repository implementation imported: {uri}")

    # ---- R-LAYER-1: only Controllers add events
    for f in p.lib:
        if not (is_feature(f.rel) or is_shell_dir(f.rel)):
            continue
        applies("R-LAYER-1")
        if is_controller(f) or is_bloc(f):
            continue
        for ln, s in f.find(r"\b\w*[bB]loc\w*\s*\.\s*add\s*\("):
            fail("R-LAYER-1", f, ln, s)

    # ---- R-VIEW-2: no state listeners
    for f in p.lib:
        applies("R-VIEW-2")
        for ln, s in f.find(r"\b(BlocListener|BlocConsumer|MultiBlocListener)\b"):
            fail("R-VIEW-2", f, ln, s)

    # ---- R-PAGE-3: dependencies through constructors only
    lookup = (
        r"\bextends\s+(InheritedWidget|InheritedModel|InheritedNotifier)\b"
        r"|\bdependOnInheritedWidgetOfExactType\b|\bgetInheritedWidgetOfExactType\b"
        r"|\bcontext\s*\.\s*(read|watch|select)\s*[<(]"
        r"|\b(Provider|BlocProvider|RepositoryProvider)\s*\.\s*of\b"
        r"|\b(BlocProvider|MultiBlocProvider|RepositoryProvider|MultiRepositoryProvider|ChangeNotifierProvider)\s*[<(]"
        r"|\b(GetIt|getIt)\b|\blocator\s*<|\bGet\s*\.\s*(find|put)\b"
    )
    for f in p.lib:
        if not (is_feature(f.rel) or is_shell_dir(f.rel)):
            continue
        applies("R-PAGE-3")
        for ln, s in f.find(lookup):
            fail("R-PAGE-3", f, ln, s)

    # ---- R-LOCAL-1: local state only in leaf widgets
    for f in p.lib:
        if not (is_feature(f.rel) or is_shell_dir(f.rel) or f.rel.startswith("lib/widget/")):
            continue
        local = f.find(r"\bsetState\s*\(|\bValueNotifier\b")
        objects = f.find(r"\b(TextEditingController|FocusNode|AnimationController|ScrollController|TabController)\s*\(")
        if objects:
            applies("R-LOCAL-1")
        if is_view(f) or is_page_widget(f):
            local += objects
        if not local:
            continue
        applies("R-LOCAL-1")
        arch_ctrls = [c for c in re.findall(r"\b(\w+Controller)\b", f.code) if c not in FRAMEWORK_CONTROLLERS]
        if arch_ctrls or "BlocBuilder" in f.code or is_view(f) or is_page_widget(f):
            why = "BlocBuilder" if "BlocBuilder" in f.code else (arch_ctrls[0] if arch_ctrls else "View/Page")
            for ln, s in local:
                fail("R-LOCAL-1", f, ln, f"{s}  [file also has {why}]")

    # ---- R-I18N-1 / R-I18N-2: user-visible text comes from the string tables
    tables: dict[str, set[str]] = {}
    i18n_dir = p.root / "assets" / "i18n"
    if i18n_dir.is_dir():
        for jf in sorted(i18n_dir.glob("*.json")):
            try:
                tables[f"assets/i18n/{jf.name}"] = set(json.loads(jf.read_text(encoding="utf-8")))
            except (ValueError, OSError):
                R["R-I18N-2"].status = "FAIL"
                R["R-I18N-2"].evidence.append(f"assets/i18n/{jf.name}: not a JSON object")
    all_keys = set().union(*tables.values()) if tables else set()

    def ui_text_file(f):
        return (is_feature(f.rel) and "/presentation/" in f.rel) or is_shell_dir(f.rel) or f.rel.startswith("lib/widget/")

    used_keys: list[tuple[DartFile, int, str]] = []
    for f in p.lib:
        ui = ui_text_file(f)
        keys_here = ui or f.rel.startswith("lib/router/")
        if ui:
            applies("R-I18N-1")
        allowed = call_spans(f.code, NON_TEXT_CALLS)
        for start, body in string_literals(f.raw):
            ln = line_of(f.code, start)
            line = f.raw_lines[ln - 1].strip() if ln - 1 < len(f.raw_lines) else ""
            if re.match(r"(import|export|part)\b", line):
                continue
            q = f.raw[start:start + 3] if f.raw[start:start + 3] in ("'''", '"""') else f.raw[start]
            close = start + 2 * len(q) + len(body)
            after = f.raw[close:close + 12]
            if re.match(r"\s*\.\s*tr\s*\(", after):
                used_keys.append((f, ln, body))
                continue
            if any(o < start < c for o, c in allowed):
                continue
            if keys_here and (body in all_keys or KEY_SHAPED.match(body)):
                used_keys.append((f, ln, body))
                continue
            if not ui:
                continue
            words = re.sub(r"\$\{[^}]*\}|\$[A-Za-z_]\w*", "", body)
            if WORDY.search(words):
                fail("R-I18N-1", f, ln, line)

    if tables or used_keys:
        applies("R-I18N-2")
    if used_keys and not tables:
        R["R-I18N-2"].status = "FAIL"
        R["R-I18N-2"].evidence.append("assets/i18n/: no string tables, but the code uses keys")
    for path, keys in tables.items():
        missing = sorted(all_keys - keys)
        if missing:
            R["R-I18N-2"].status = "FAIL"
            R["R-I18N-2"].evidence.append(f"{path}: missing keys present in other tables: {', '.join(missing[:8])}")
    for f, ln, key in used_keys:
        absent = [path for path, keys in tables.items() if key not in keys]
        if tables and absent:
            fail("R-I18N-2", f, ln, f"key '{key}' missing from {', '.join(absent)}")

    # ---- R-EITHER-1: no fold, no `!` in feature / domain / page code
    for f in p.lib:
        applies("R-EITHER-1")
        for ln, s in f.find(r"\.\s*fold\s*\(\s*\("):
            fail("R-EITHER-1", f, ln, s)
        if is_feature(f.rel) or is_shell_dir(f.rel) or f.rel.startswith("lib/domain/"):
            for ln, s in f.find(r"[\w)\]]!(?=[.;,)\]\s?])(?!=)"):
                fail("R-EITHER-1", f, ln, s)

    # ---- R-SEC-1: no live secrets (raw text, strings included)
    secret_rx = re.compile(r"(?i)((api[_-]?key|secret|access[_-]?token|password|passwd)\s*[:=]\s*['\"][A-Za-z0-9_\-./+]{16,}['\"])|(sk-[A-Za-z0-9]{20,})|(AKIA[0-9A-Z]{16})|(-----BEGIN [A-Z ]*PRIVATE KEY-----)")
    for f in p.lib:
        applies("R-SEC-1")
        for i, line in enumerate(f.raw_lines, 1):
            if secret_rx.search(line) and not re.search(r"(?i)(placeholder|your[_-]|xxx|example|changeme|dummy|fake)", line):
                fail("R-SEC-1", f, i, line.strip())

    return R


def run_flutter(root: Path) -> dict[str, tuple[int, str]]:
    out = {}
    for name, cmd in (("analyze", ["flutter", "analyze"]), ("test", ["flutter", "test"])):
        try:
            pr = subprocess.run(cmd, cwd=root, capture_output=True, text=True, timeout=900)
            out[name] = (pr.returncode, (pr.stdout + pr.stderr)[-3000:])
        except Exception as e:  # noqa: BLE001
            out[name] = (-1, str(e))
    return out


def main(argv: list[str]) -> int:
    args = [a for a in argv[1:] if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    root = Path(args[0]).resolve()
    if not (root / "lib").is_dir():
        print(f"not a Flutter project (no lib/): {root}")
        return 2
    results = run_checks(Project(root))
    flutter = run_flutter(root) if "--run-flutter" in argv else {}

    if "--json" in argv:
        print(json.dumps({
            "root": str(root),
            "rules": {k: {"status": v.status, "evidence": v.evidence, "note": v.note.strip()} for k, v in results.items()},
            "flutter": {k: {"exit": c, "tail": t} for k, (c, t) in flutter.items()},
        }, ensure_ascii=False, indent=2))
    else:
        counts = {"PASS": 0, "FAIL": 0, "N/A": 0}
        for rid in RULES:
            r = results[rid]
            counts[r.status] += 1
            print(f"{r.status:4}  {rid}" + (f"  ({r.note.strip()})" if r.note.strip() else ""))
            for e in r.evidence[:15]:
                print(f"      {e}")
            if len(r.evidence) > 15:
                print(f"      … {len(r.evidence) - 15} more")
        for k, (c, t) in flutter.items():
            print(f"{'PASS' if c == 0 else 'FAIL'}  flutter {k} (exit {c})")
            if c != 0:
                print("      " + t[-1500:].replace("\n", "\n      "))
        print(f"\nscript rules: {counts['PASS']} pass, {counts['FAIL']} fail, {counts['N/A']} n/a")
    failed = any(r.status == "FAIL" for r in results.values()) or any(c != 0 for c, _ in flutter.values())
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
