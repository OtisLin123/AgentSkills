#!/usr/bin/env python3
"""Deterministic checker for the (script) rules in ARCHITECTURE.md.

Usage:
    python3 check_rules.py <flutter_project_root> [--json] [--run-flutter]

Prints one line per rule: PASS / FAIL / N/A, followed by evidence lines
(`path:line: snippet`) for failures. Exit code 1 when any rule fails.

The checks are heuristics over paths, imports, and source text (comments and
string contents stripped). They are intentionally strict: a false positive is
reported with evidence so a reader can dismiss it, rather than hidden.
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

# Flutter / Dart framework classes whose names end in Controller/Bloc but are
# not architecture Controllers.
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
    "R-LAY-1", "R-LAY-2", "R-DEP-1", "R-DEP-2", "R-LAYER-1", "R-LAYER-2", "R-LAYER-3",
    "R-VIEW-1", "R-VIEW-2", "R-VIEW-3", "R-VIEW-4", "R-VIEW-5", "R-VIEW-6",
    "R-LOCAL-1", "R-CTRL-1", "R-CTRL-3", "R-CTRL-8", "R-BLOC-1", "R-BLOC-2",
    "R-STATE-1", "R-STATE-2", "R-PAGE-4", "R-PAGE-5", "R-RESP-1",
    "R-NAV-5", "R-NAV-6", "R-NAV-9", "R-UC-1", "R-REPO-1", "R-REPO-2", "R-ERR-1",
    "R-EITHER-1", "R-EITHER-2", "R-SEC-1", "R-COMP-1", "R-COMP-2", "R-COMP-3",
    "R-COMP-4", "R-TEST-1", "R-TEST-3", "R-I18N-1", "R-I18N-2",
]

# Calls whose string arguments are not user-visible text.
NON_TEXT_CALLS = r"tr|Key|FlutterError|Exception|StateError|ArgumentError|UnimplementedError|UnsupportedError|AssertionError|ValueKey|ObjectKey|GlobalKey|PageStorageKey|LabeledGlobalKey|debugPrint|assert|log|pragma|Uri\.parse|RegExp|DateFormat"
KEY_SHAPED = re.compile(r"^[a-z][A-Za-z0-9_]*(\.[A-Za-z0-9_]+)+$")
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
def is_view(f): return f.name.endswith("_view.dart")
def is_page_widget(f): return is_page_dir(f.rel) and f.name.endswith("_page.dart")
def is_factory(f): return f.name.endswith("_page_factory.dart")
def is_controller(f): return f.name.endswith("_controller.dart") and (is_feature(f.rel) or is_page_dir(f.rel))
def is_bloc(f): return f.name.endswith("_bloc.dart") and (is_feature(f.rel) or is_page_dir(f.rel))
def is_state(f): return f.name.endswith("_state.dart") and "/bloc/" in f.rel and (is_feature(f.rel) or is_page_dir(f.rel))
def is_event(f): return f.name.endswith("_event.dart") and "/bloc/" in f.rel
def is_domain_usecase(f):
    return f.name.endswith("_usecase.dart") and (is_feature(f.rel) or f.rel.startswith("lib/domain/"))
def is_repo_impl(rel):
    n = rel.rsplit("/", 1)[-1]
    return rel.startswith("lib/repository/") and "/" not in rel[len("lib/repository/"):] \
        and n.endswith("_repository.dart") and not n.startswith("i_")
def is_repo_iface(rel):
    n = rel.rsplit("/", 1)[-1]
    return rel.startswith("lib/repository/") and n.startswith("i_") and n.endswith("_repository.dart")
def is_app_shell(r): return r.startswith("lib/app/") or r == "lib/main.dart"


def class_names(f: DartFile, suffix: str) -> list[str]:
    return re.findall(rf"\bclass\s+(\w+{suffix})\b", f.code)


def arch_ctor_calls(f: DartFile, project_classes: set[str]) -> list[tuple[int, str]]:
    """Constructor calls of project UseCases / BLoCs / Controllers."""
    # a class's own body holds its constructor declarations, never calls of itself
    own = []
    for cm in re.finditer(r"\bclass\s+(\w+)[^{]*\{", f.code):
        o, c = block_after(f.code, cm.end() - 1)
        own.append((cm.group(1), o, c))
    hits = []
    for m in re.finditer(r"(?<![\w.])(?:new\s+|const\s+)?([A-Z]\w*(?:Usecase|UseCase|Bloc|Controller))\s*\(", f.code):
        name = m.group(1)
        if name in FRAMEWORK_CONTROLLERS or name.endswith(("ConvertUsecase", "ConvertUseCase")):
            continue
        if name not in project_classes:
            continue
        if any(cls == name and o <= m.start() <= c for cls, o, c in own):
            continue
        before = f.code[max(0, m.start() - 12):m.start()]
        if re.search(r"\b(class|factory)\s+$", before):
            continue
        ln = line_of(f.code, m.start())
        hits.append((ln, f.raw_lines[ln - 1].strip()))
    return hits


# ---------------------------------------------------------------- checks

def run_checks(p: Project) -> dict[str, Result]:
    R = {rid: Result(rid) for rid in RULES}

    def fail(rid, f, line, snip):
        R[rid].status = "FAIL"
        e = f.ev(line, snip)
        if e not in R[rid].evidence:
            R[rid].evidence.append(e)

    def applies(rid, cond=True):
        if cond and R[rid].status == "N/A":
            R[rid].status = "PASS"

    project_classes = set()
    for f in p.lib:
        project_classes.update(re.findall(r"\bclass\s+(\w+(?:Usecase|UseCase|Bloc|Controller))\b", f.code))

    # ---- R-LAY-1: role files at their paths
    placement = [
        (r"_view\.dart$", r"^lib/feature/[^/]+/presentation/[^/]+/[^/]+_view\.dart$", "View outside lib/feature/<f>/presentation/<module>/"),
        (r"_page_factory\.dart$", r"^lib/page/[^/]+/[^/]+_page_factory\.dart$", "page factory outside lib/page/<page>/"),
        (r"_page_data\.dart$", r"^lib/page/[^/]+/model/", "PageData outside lib/page/<page>/model/"),
        (r"_page_result\.dart$", r"^lib/page/[^/]+/model/", "PageResult outside lib/page/<page>/model/"),
        (r"_(bloc|event|state)\.dart$", r"(^lib/app/|/bloc/)", "BLoC file outside a bloc/ folder"),
        (r"_entities\.dart$", r"/domain/entities/", "entity outside domain/entities/"),
        (r"_dto\.dart$", r"^lib/repository/domain/model/", "DTO outside lib/repository/domain/model/"),
        (r"_api_error\.dart$", r"^lib/service/domain/enum/", "error enum outside lib/service/domain/enum/"),
        (r"_usecase\.dart$", r"(/domain/usecase/|^lib/service/domain/usecase/)", "UseCase outside domain/usecase/"),
        (r"_repository\.dart$", r"^lib/repository/[^/]+$", "repository outside lib/repository/"),
    ]
    for f in p.lib:
        # app shell, router and service infrastructure are fixed by flutter-bootstrap;
        # only error enums / converters there have a prescribed place.
        if (is_app_shell(f.rel) or f.rel.startswith(("lib/router/", "lib/service/"))) \
                and (f.name.startswith("i_") or not f.name.endswith(("_dto.dart", "_api_error.dart", "_api_error_convert_usecase.dart"))):
            continue
        for name_rx, path_rx, msg in placement:
            if re.search(name_rx, f.name):
                applies("R-LAY-1")
                if not re.search(path_rx, f.rel):
                    fail("R-LAY-1", f, 1, msg)
        if f.name.endswith("_page.dart") and not is_app_shell(f.rel) and not f.rel.startswith("lib/router/"):
            applies("R-LAY-1")
            if not re.match(r"^lib/page/[^/]+/[^/]+_page\.dart$", f.rel):
                fail("R-LAY-1", f, 1, "Page outside lib/page/<page>/")
    for name in ("lib/app/app_dependencies.dart", "lib/app/layout/app_layout.dart",
                 "lib/router/app_navigator.dart", "lib/router/result_holder.dart",
                 "lib/router/route_exit_listener.dart"):
        applies("R-LAY-1")
        if name not in p.by_rel:
            R["R-LAY-1"].status = "FAIL"
            R["R-LAY-1"].evidence.append(f"{name}: missing")

    # ---- R-LAY-2: module folder shape
    feat = p.root / "lib" / "feature"
    if feat.exists():
        for mod in sorted(feat.glob("*/presentation/*")):
            if not mod.is_dir() or mod.name == "widget":
                continue
            applies("R-LAY-2")
            views = list(mod.glob("*_view.dart"))
            ctrls = list(mod.glob("*_controller.dart"))
            bloc = (mod / "bloc").is_dir()
            if len(views) != 1 or len(ctrls) != 1 or not bloc:
                rel = mod.relative_to(p.root).as_posix()
                R["R-LAY-2"].status = "FAIL"
                R["R-LAY-2"].evidence.append(f"{rel}: views={len(views)} controllers={len(ctrls)} bloc/={bloc}")

    # ---- R-DEP-1 / R-DEP-2: import table
    for f in p.lib:
        for line, uri, tgt in p.imports(f):
            if not tgt.startswith("lib/"):
                continue
            src = f.rel
            bad = None
            if src.startswith("lib/page/"):
                own = "/".join(src.split("/")[:3]) + "/"
                if tgt.startswith("lib/page/") and not tgt.startswith(own) \
                        and not re.match(r"^lib/page/[^/]+/model/", tgt):
                    bad = "page imports another page (only its model/ PageData / PageResult)"
                elif is_repo_impl(tgt):
                    bad = "page imports a repository implementation"
                elif tgt.startswith("lib/router/") and tgt not in ("lib/router/app_navigator.dart", "lib/router/result_holder.dart", "lib/router/route_exit_listener.dart"):
                    bad = "page imports router internals (only app_navigator / result_holder / route_exit_listener)"
                elif tgt.startswith("lib/service/") and not tgt.startswith("lib/service/domain/enum/"):
                    bad = "page imports service internals"
            elif src.startswith("lib/router/"):
                if tgt.startswith("lib/feature/"):
                    bad = "router imports a feature"
            elif src.startswith("lib/feature/"):
                fa = src.split("/")[2]
                if tgt.startswith("lib/page/"):
                    bad = "feature imports a page"
                elif tgt.startswith("lib/feature/") and tgt.split("/")[2] != fa:
                    bad = "feature imports another feature"
                elif is_repo_impl(tgt):
                    bad = "feature imports a repository implementation"
                elif tgt.startswith("lib/router/"):
                    bad = "feature imports router"
                else:
                    sm = re.match(r"lib/feature/[^/]+/presentation/([^/]+)/", src)
                    tm = re.match(r"lib/feature/[^/]+/presentation/([^/]+)/", tgt)
                    if sm and tm and sm.group(1) != tm.group(1):
                        bad = "module imports another module"
            elif src.startswith("lib/domain/"):
                if tgt.startswith(("lib/feature/", "lib/page/")):
                    bad = "lib/domain imports feature/page"
            elif src.startswith("lib/repository/"):
                if tgt.startswith(("lib/feature/", "lib/page/", "lib/domain/")):
                    bad = "repository imports feature/page/domain"
            if src.startswith(("lib/page/", "lib/router/", "lib/feature/", "lib/domain/", "lib/repository/")):
                applies("R-DEP-1")
            if bad:
                fail("R-DEP-1", f, line, f"{bad}: {uri}")
            if is_repo_impl(tgt):
                applies("R-DEP-2")
                if src != "lib/app/app_dependencies.dart":
                    fail("R-DEP-2", f, line, f"repository implementation imported: {uri}")

    # ---- R-LAYER-1: bloc.add only in Controllers
    for f in p.lib:
        if not (is_feature(f.rel) or is_page_dir(f.rel)):
            continue
        applies("R-LAYER-1")
        if is_controller(f) or is_bloc(f):
            continue
        for ln, s in f.find(r"\b\w*[bB]loc\w*\s*\.\s*add\s*\("):
            fail("R-LAYER-1", f, ln, s)

    # ---- R-LAYER-2: BLoC takes UseCases only
    for f in p.files(is_bloc):
        applies("R-LAYER-2")
        for ln, s in f.find(r"\b\w*Repository\b"):
            fail("R-LAYER-2", f, ln, s)

    # ---- R-LAYER-3: UseCase takes repository interfaces only
    for f in p.files(is_domain_usecase):
        applies("R-LAYER-3")
        for ln, s in f.find(r"\b(?!I[A-Z])[A-Z]\w*Repository\b"):
            fail("R-LAYER-3", f, ln, s)

    # ---- Views
    for f in p.files(is_view):
        for rid in ("R-VIEW-1", "R-VIEW-2", "R-VIEW-3", "R-VIEW-5", "R-VIEW-6"):
            applies(rid)
        if not f.has(r"class\s+\w+View\s+extends\s+StatelessWidget"):
            fail("R-VIEW-1", f, 1, "no `class XxxView extends StatelessWidget`")
        for ln, s in f.find(r"extends\s+(StatefulWidget|State<)"):
            fail("R-VIEW-1", f, ln, s)
        for ln, s in f.find(r"\.\s*(init|dispose)\s*\(\s*\)"):
            fail("R-VIEW-2", f, ln, s)
        for m in re.finditer(r"BlocBuilder\s*<", f.code):
            window = f.code[m.start():m.start() + 400]
            if not re.search(r"\bbloc\s*:", window):
                fail("R-VIEW-3", f, line_of(f.code, m.start()), "BlocBuilder without `bloc:` argument")
        for ln, s in f.find(r"\b(StreamBuilder|ListenableBuilder|AnimatedBuilder|ValueListenableBuilder)\b"):
            if "bloc" in s.lower():
                fail("R-VIEW-3", f, ln, s)
        ctrl_fields = re.findall(r"final\s+(\w+Controller)\s+\w+\s*;", f.code)
        if not [c for c in ctrl_fields if c not in FRAMEWORK_CONTROLLERS]:
            fail("R-VIEW-5", f, 1, "View has no `final XxxController` field")
        for ln, s in f.find(r"\b(AppNavigator|AppGoRouter|GoRouter|Navigator\s*\.|context\s*\.\s*(go|push|pop|replace|goNamed|pushNamed)\b)"):
            fail("R-VIEW-6", f, ln, s)

    # ---- R-VIEW-4: no BlocListener / BlocConsumer / context.read (everywhere)
    for f in p.lib:
        applies("R-VIEW-4")
        for ln, s in f.find(r"\b(BlocListener|BlocConsumer|MultiBlocListener)\b|context\s*\.\s*(read|watch|select)\s*<|BlocProvider\s*\.\s*of\b"):
            fail("R-VIEW-4", f, ln, s)

    # ---- R-LOCAL-1: local state only in leaf widgets
    for f in p.lib:
        if not (is_feature(f.rel) or is_page_dir(f.rel) or f.rel.startswith("lib/widget/")):
            continue
        local = f.find(r"\bsetState\s*\(|\bValueNotifier\b")
        objects = f.find(r"\b(TextEditingController|FocusNode|AnimationController|ScrollController|TabController)\s*\(")
        if objects:
            applies("R-LOCAL-1")   # local state exists somewhere; leaf widgets are allowed to hold it
        if is_view(f) or is_page_widget(f):
            # local-state objects belong in leaf widgets, never in a View or Page
            local += objects
        if not local:
            continue
        applies("R-LOCAL-1")
        arch_ctrls = [c for c in re.findall(r"\b(\w+Controller)\b", f.code) if c not in FRAMEWORK_CONTROLLERS]
        if arch_ctrls or "BlocBuilder" in f.code or is_view(f) or is_page_widget(f):
            for ln, s in local:
                fail("R-LOCAL-1", f, ln, f"{s}  [file also has {'BlocBuilder' if 'BlocBuilder' in f.code else (arch_ctrls[0] if arch_ctrls else 'View/Page role')}]")

    # ---- Controllers
    for f in p.files(is_controller):
        for rid in ("R-CTRL-1", "R-CTRL-3", "R-CTRL-8"):
            applies(rid)
        for ln, s in f.find(r"(extends|with)\s+ChangeNotifier"):
            fail("R-CTRL-1", f, ln, s)
        if not f.has(r"final\s+\w+Bloc\s+bloc\b"):
            fail("R-CTRL-1", f, 1, "no `final XxxBloc bloc` field")
        dm = re.search(r"\bdispose\s*\(\s*\)", f.code)
        if not dm:
            fail("R-CTRL-8", f, 1, "no dispose()")
        else:
            o, c = block_after(f.code, dm.end())
            arrow = f.code[dm.end():dm.end() + 80]
            body = f.code[o:c] if o != -1 else ""
            if "bloc.close()" not in body.replace(" ", "") and not re.match(r"\s*(async\s*)?=>\s*bloc\s*\.\s*close\s*\(", arrow):
                fail("R-CTRL-8", f, line_of(f.code, dm.start()), "dispose() does not call bloc.close()")
        # sync intents: `void name(...)` other than init/dispose contain only bloc.add statements
        for m in re.finditer(r"^\s*void\s+(\w+)\s*\(([^)]*)\)\s*(=>|\{)", f.code, re.M):
            name = m.group(1)
            if name in ("init", "dispose") or name.startswith("_"):
                continue
            if m.group(3) == "=>":
                end = f.code.find(";", m.end())
                body = f.code[m.end():end]
            else:
                o, c = block_after(f.code, m.end() - 1)
                body = f.code[o + 1:c]
            stmts = [s.strip() for s in re.split(r";", body) if s.strip()]
            others = [s for s in stmts if not re.match(r"(_?bloc)\s*\.\s*add\s*\(", s)]
            if others or not stmts:
                fail("R-CTRL-3", f, line_of(f.code, m.start()), f"void {name}(): body is not only bloc.add: {' ; '.join(others)[:100]}")

    # ---- BLoC: Completer contract
    event_files = {f.rel: f for f in p.lib if is_event(f)}
    for f in p.files(is_bloc):
        applies("R-BLOC-1")
        events_code = "\n".join(ef.code for ef in event_files.values() if ef.rel.rsplit("/", 1)[0] == f.rel.rsplit("/", 1)[0])
        for m in re.finditer(r"\bon\s*<\s*(\w+)\s*>\s*\(\s*(\w+|\()", f.code):
            ev, handler = m.group(1), m.group(2)
            if handler == "(":
                # inline lambda: body is everything up to the matching `)` of on<...>(
                depth, k = 1, m.end()
                while k < len(f.code) and depth:
                    depth += {"(": 1, ")": -1}.get(f.code[k], 0)
                    k += 1
                body = f.code[m.end():k]
            else:
                hm = re.search(rf"\b{handler}\s*\([^)]*\)\s*(async\s*)?\{{", f.code[m.end():])
                if not hm:
                    continue
                o, c = block_after(f.code, m.end() + hm.start())
                body = ("async " if hm.group(1) else "") + f.code[o:c]
            # an `async` handler (closure or method) is awaiting work, even when it only returns a Future
            awaits = re.search(r"\b(await|async)\b", body) is not None
            cm = re.search(rf"class\s+{ev}\b", events_code)
            if not cm:
                continue
            eo, ec = block_after(events_code, cm.end())
            ebody = events_code[eo:ec]
            has_done = re.search(r"final\s+Completer\s*<\s*Either\s*<\s*\w+\s*,\s*void\s*>\s*>\s*onDone\b", ebody)
            any_completer = "Completer" in ebody
            if awaits and not has_done:
                fail("R-BLOC-1", f, line_of(f.code, m.start()), f"{ev}: handler awaits but event lacks `final Completer<Either<XxxApiError, void>> onDone`")
            if not awaits and any_completer:
                fail("R-BLOC-1", f, line_of(f.code, m.start()), f"{ev}: sync handler but event carries a Completer")
    for f in p.lib:
        if not (is_feature(f.rel) or is_page_dir(f.rel)):
            continue
        for ln, s in f.find(r"Completer\s*<\s*Either\s*<"):
            applies("R-BLOC-2")
            if not re.search(r"Completer\s*<\s*Either\s*<[^,<>]+(<[^<>]*>)?\s*,\s*void\s*>\s*>", f.lines[ln - 1]):
                fail("R-BLOC-2", f, ln, s)

    # ---- State
    for f in p.files(is_state):
        applies("R-STATE-1")
        applies("R-STATE-2")
        for ln, s in f.find(r"\bEquatable\b|\bprops\b|\bsealed\s+class\b|\babstract\s+class\b|\bextends\s+\w+State\b"):
            fail("R-STATE-1", f, ln, s)
        classes = re.findall(r"^\s*class\s+(\w+)", f.code, re.M)
        if len(classes) != 1:
            fail("R-STATE-1", f, 1, f"expected one state class, found {classes}")
        if "copyWith" not in f.code:
            fail("R-STATE-1", f, 1, "no copyWith")
        for cm in re.finditer(r"^\s*class\s+\w+[^{]*\{", f.code, re.M):
            o, c = block_after(f.code, cm.end() - 1)
            depth = 0
            for k, line in enumerate(f.code[o + 1:c].split("\n")):
                if depth == 0 and re.match(r"\s*(late\s+)?(?!final\b|static\b|const\b|return\b)([A-Za-z_][\w<>?, ]*?)\??\s+[a-z_]\w*\s*(=[^=>].*)?;\s*$", line):
                    ln = line_of(f.code, o) + k
                    fail("R-STATE-2", f, ln, line.strip())
                depth += line.count("{") + line.count("(") - line.count("}") - line.count(")")

    # ---- Page lifecycle
    for f in p.files(is_page_widget):
        ctrls = [c for c in re.findall(r"\b(\w+Controllers?)\b", f.code) if c not in FRAMEWORK_CONTROLLERS]
        uses_factory = re.search(r"\b\w+PageFactory\s*\.\s*\w+\s*\(", f.code)
        if not ctrls and not uses_factory:
            continue
        applies("R-PAGE-4")
        applies("R-PAGE-5")
        if not uses_factory:
            fail("R-PAGE-4", f, 1, "Page uses Controllers but never calls its PageFactory")
        else:
            ln = line_of(f.code, uses_factory.start())
            line = f.lines[ln - 1]
            init = re.search(r"void\s+initState\s*\(\s*\)", f.code)
            in_init = False
            if init:
                o, c = block_after(f.code, init.end())
                in_init = o <= uses_factory.start() <= c
            if not (re.search(r"\blate\s+final\b", line) or in_init):
                fail("R-PAGE-4", f, ln, f"factory called outside `late final` field / initState: {f.raw_lines[ln - 1].strip()}")
        for ln, s in arch_ctor_calls(f, project_classes):
            fail("R-PAGE-4", f, ln, s)
        if not f.has(r"extends\s+StatefulWidget"):
            fail("R-PAGE-5", f, 1, "Page with Controllers is not a StatefulWidget")
        for name in ("initState", "dispose"):
            mm = re.search(rf"void\s+{name}\s*\(\s*\)", f.code)
            call = "init" if name == "initState" else "dispose"
            if not mm:
                fail("R-PAGE-5", f, 1, f"no {name}()")
                continue
            o, c = block_after(f.code, mm.end())
            if not re.search(rf"\.\s*{call}\s*\(\s*\)", f.code[o:c].replace(f"super.{name}()", "")):
                fail("R-PAGE-5", f, line_of(f.code, mm.start()), f"{name}() does not call .{call}() on Controllers")
        for ln, s in f.find(r"\bsetState\s*\("):
            fail("R-PAGE-5", f, ln, s)

    # ---- R-RESP-1: no width literals outside AppLayout
    for f in p.lib:
        if f.rel == "lib/app/layout/app_layout.dart":
            continue
        applies("R-RESP-1")
        for ln, s in f.find(r"(\b(width|maxWidth|shortestSide)\b\s*[<>]=?\s*\d)|(\d\s*[<>]=?\s*[\w.()]*\b(width|maxWidth|shortestSide)\b)"):
            fail("R-RESP-1", f, ln, s)

    # ---- Navigation
    nav_ok = {"lib/router/app_navigator.dart", "lib/router/app_go_router.dart"}
    for f in p.lib:
        applies("R-NAV-5")
        if f.rel not in nav_ok:
            for ln, s in f.find(r"(\bcontext|GoRouter\s*\.\s*of\s*\([^)]*\)|\bAppGoRouter\s*\.\s*instance|\brouter)\s*\.\s*(go|push|pop|goNamed|pushNamed|replace|pushReplacement|replaceNamed|pushReplacementNamed)\s*[<(]"):
                fail("R-NAV-5", f, ln, s)
        if is_feature(f.rel) or f.rel.startswith("lib/domain/"):
            for ln, s in f.find(r"\bAppNavigator\b"):
                fail("R-NAV-5", f, ln, f"AppNavigator used outside a Page: {s}")
        if f.rel not in nav_ok:
            applies("R-NAV-6")
            for ln, s in f.find(r"\bpush\s*<|\bextra\s*:"):
                if f.rel.startswith("lib/router/") and "extra" in s:
                    continue
                fail("R-NAV-6", f, ln, s)
    navf = p.by_rel.get("lib/router/app_navigator.dart")
    if navf:
        applies("R-NAV-6")
        for m in re.finditer(r"^\s*([\w<>?, ]+?)\s+([a-z]\w*)\s*\(\s*BuildContext\b", navf.code, re.M):
            ret = re.sub(r"^(static\s+)?", "", m.group(1).strip())
            if not re.fullmatch(r"(Future\s*<\s*(void|\w+PageResult)\s*>|void)", ret):
                fail("R-NAV-6", navf, line_of(navf.code, m.start()), f"{m.group(2)} returns `{ret}` (want Future<void> or Future<XxxPageResult>)")
    for f in p.lib:
        applies("R-NAV-9")
        for ln, s in f.find(r"\bPageResult\s*<|\bclass\s+PageResult\b"):
            fail("R-NAV-9", f, ln, s)
        if f.rel == "lib/router/page_result.dart":
            fail("R-NAV-9", f, 1, "generic router/page_result.dart present")

    # ---- UseCase / repository / errors
    for f in p.files(is_domain_usecase):
        applies("R-UC-1")
        if not f.has(r"Either\s*<\s*ApiFailure\s*<\s*\w+ApiError\s*>"):
            fail("R-UC-1", f, 1, "no `Either<ApiFailure<XxxApiError>, …>` return")
        if len(re.findall(r"^\s*class\s+\w+", f.code, re.M)) > 1:
            fail("R-UC-1", f, 1, "more than one class in a UseCase file")
    repo_dir = p.root / "lib" / "repository"
    for iface in [f for f in p.lib if is_repo_iface(f.rel)]:
        applies("R-REPO-1")
        applies("R-REPO-2")
        stem = iface.name[2:-len("_repository.dart")]
        for need in (f"{stem}_mock_repository.dart", f"{stem}_repository.dart"):
            if not (repo_dir / need).exists():
                fail("R-REPO-1", iface, 1, f"missing lib/repository/{need}")
        for m in re.finditer(r"^\s*([\w<>?, ]+?)\s+(\w+)\s*\([^)]*\)\s*;", iface.code, re.M):
            if not re.match(r"Future\s*<\s*Either\s*<\s*ApiFailure\s*<\s*\w+ApiError\s*>\s*,", m.group(1)):
                fail("R-REPO-2", iface, line_of(iface.code, m.start()), f"{m.group(2)} returns `{m.group(1)}`")
    for f in p.lib:
        if f.name.endswith("_dto.dart"):
            applies("R-REPO-1")
            for need in ("fromJson", "toJson", "copyWith"):
                if need not in f.code:
                    fail("R-REPO-1", f, 1, f"DTO has no {need}")
    enum_dir = p.root / "lib" / "service" / "domain" / "enum"
    for f in p.lib:
        if f.rel.startswith("lib/service/domain/enum/") and f.name.endswith("_api_error.dart") and f.name != "api_http_error.dart":
            applies("R-ERR-1")
            enums = re.findall(r"\benum\s+(\w+)", f.code)
            if len(enums) != 1:
                fail("R-ERR-1", f, 1, f"expected one enum, found {enums}")
            stem = f.name[:-len("_api_error.dart")]
            conv = p.root / "lib" / "service" / "domain" / "usecase" / f"{stem}_api_error_convert_usecase.dart"
            if not conv.exists():
                fail("R-ERR-1", f, 1, f"missing {conv.relative_to(p.root).as_posix()}")
        for ln, s in f.find(r"\benum\s+\w+ApiError\b"):
            applies("R-ERR-1")
            if not f.rel.startswith("lib/service/domain/enum/"):
                fail("R-ERR-1", f, ln, f"ApiError enum outside lib/service/domain/enum/: {s}")
        for ln, s in f.find(r"\bDomainError\b"):
            applies("R-ERR-1")
            fail("R-ERR-1", f, ln, f"`DomainError` name used: {s}")

    # ---- Either
    for f in p.lib:
        applies("R-EITHER-1")
        for ln, s in f.find(r"\.\s*fold\s*\(\s*\("):
            fail("R-EITHER-1", f, ln, s)
        if is_feature(f.rel) or is_page_dir(f.rel) or f.rel.startswith("lib/domain/"):
            applies("R-EITHER-2")
            for ln, s in f.find(r"[\w)\]]!(?=[.;,)\]\s?])(?!=)"):
                fail("R-EITHER-2", f, ln, s)

    # ---- Security (raw text, strings included)
    secret_rx = re.compile(r"(?i)((api[_-]?key|secret|access[_-]?token|password|passwd)\s*[:=]\s*['\"][A-Za-z0-9_\-./+]{16,}['\"])|(sk-[A-Za-z0-9]{20,})|(AKIA[0-9A-Z]{16})|(-----BEGIN [A-Z ]*PRIVATE KEY-----)")
    for f in p.lib:
        applies("R-SEC-1")
        for i, line in enumerate(f.raw_lines, 1):
            if secret_rx.search(line) and not re.search(r"(?i)(placeholder|your[_-]|xxx|example|changeme|dummy|fake)", line):
                fail("R-SEC-1", f, i, line.strip())

    # ---- Composition
    for f in p.lib:
        applies("R-COMP-1")
        if f.rel == "lib/app/app_dependencies.dart":
            if "USE_MOCK" not in f.raw:
                fail("R-COMP-1", f, 1, "app_dependencies.dart does not read USE_MOCK")
            continue
        for i, line in enumerate(f.raw_lines, 1):
            if "USE_MOCK" in line and "//" not in line.split("USE_MOCK")[0]:
                fail("R-COMP-1", f, i, line.strip())
        for ln, s in f.find(r"\b\w+MockRepository\s*\("):
            if f.rel.startswith("lib/repository/"):
                continue
            fail("R-COMP-1", f, ln, s)
    if "lib/app/app_dependencies.dart" not in p.by_rel:
        R["R-COMP-1"].status = "FAIL"
        R["R-COMP-1"].evidence.append("lib/app/app_dependencies.dart: missing")
    for f in p.lib:
        if is_app_shell(f.rel) or f.rel.startswith(("lib/service/", "lib/repository/")):
            continue
        applies("R-COMP-2")
        if is_factory(f):
            continue
        for ln, s in arch_ctor_calls(f, project_classes):
            fail("R-COMP-2", f, ln, s)
        if f.rel.startswith("lib/router/"):
            for ln, s in f.find(r"\b\w+PageFactory\s*\.\s*\w+\s*\("):
                fail("R-COMP-2", f, ln, f"factory called from router: {s}")
    cfg = p.by_rel.get("lib/router/go_router_config.dart")
    if cfg:
        applies("R-COMP-3")
        for ln, s in arch_ctor_calls(cfg, project_classes):
            fail("R-COMP-3", cfg, ln, s)
        for ln, s in cfg.find(r"\b\w+(PageFactory|Usecase|UseCase)\b\s*[.(]"):
            fail("R-COMP-3", cfg, ln, s)
    for f in p.lib:
        if not (is_feature(f.rel) or is_page_dir(f.rel)):
            continue
        applies("R-COMP-4")
        for ln, s in f.find(r"\b(GetIt|getIt|locator\s*<|Provider\s*\.\s*of|RepositoryProvider|BlocProvider|MultiBlocProvider|Get\s*\.\s*(find|put))\b"):
            fail("R-COMP-4", f, ln, s)

    # ---- Tests
    test_names = {t.name for t in p.test}
    def need_test(f: DartFile, suffix: str):
        applies("R-TEST-1")
        want = f.name[:-5] + "_test.dart"
        if want not in test_names:
            R["R-TEST-1"].status = "FAIL"
            R["R-TEST-1"].evidence.append(f"{f.rel}: no {suffix} test `{want}` under test/")
        else:
            mirror = "test/" + f.rel[len("lib/"):-5] + "_test.dart"
            if not (p.root / mirror).exists():
                R["R-TEST-1"].note += f" {want} not at mirrored path {mirror};"
    for f in p.files(is_domain_usecase):
        need_test(f, "UseCase")
    for f in p.files(is_bloc):
        need_test(f, "BLoC")
    for f in p.files(is_view):
        need_test(f, "View")
    for f in p.files(is_page_widget):
        fac = p.by_rel.get(f.rel.replace("_page.dart", "_page_factory.dart"))
        n_ctrl = len(set(re.findall(r"\b(\w+Controller)\s*\(", fac.code))) if fac else 0
        n_view = len(set(re.findall(r"\b(\w+View)\s*\(", f.code)))
        if n_ctrl >= 2 or n_view >= 2:
            need_test(f, "Page (coordination)")
    for t in p.test:
        applies("R-TEST-3")
        for ln, s in t.find(r"\bmatchesGoldenFile\b|\bgolden_toolkit\b|\balchemist\b"):
            fail("R-TEST-3", t, ln, s)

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
        return (is_feature(f.rel) and "/presentation/" in f.rel) or is_page_dir(f.rel) or f.rel.startswith("lib/widget/")

    used_keys: list[tuple[DartFile, int, str]] = []
    for f in p.lib:
        tr_spans = call_spans(f.code, "tr")
        for o, c in tr_spans:
            m = re.match(r"\(\s*(['\"])([^'\"$]+)\1", f.raw[o:c + 1])
            if m:
                used_keys.append((f, line_of(f.code, o), m.group(2)))
        if not ui_text_file(f):
            continue
        applies("R-I18N-1")
        allowed = call_spans(f.code, NON_TEXT_CALLS)
        for start, body in string_literals(f.raw):
            ln = line_of(f.code, start)
            line = f.raw_lines[ln - 1].strip() if ln - 1 < len(f.raw_lines) else ""
            if re.match(r"(import|export|part)\b", line):
                continue
            if any(o < start < c for o, c in allowed):
                continue
            if KEY_SHAPED.match(body):
                used_keys.append((f, ln, body))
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
