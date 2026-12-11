#!/usr/bin/env python3
# Build every document of this repository with pdfLaTeX, LuaLaTeX and XeLaTeX
# (and, in tex-qtex, the qbook and qarticle examples with several sets of
# class options, a German document and an obfuscated one) and check the
# results:
#   - the run finishes, with no error, warning, overfull or underfull box and
#     no missing character in the log;
#   - the PDF uses no fallback font (Computer Modern, Latin Modern Roman or
#     Mono, TeX Gyre, DejaVu);
#   - page labels are unique;
#   - the three engines produce the same number of pages; lines that break
#     differently are reported, not counted as failures (see the README:
#     XeLaTeX can tip near-equal line breaks differently).
# The same script is used in tex-qtex, tex-qthesis and tex-qdissertation; it
# finds out which repository it is in.
#
# Usage: python3 scripts/test.py [--quick] [--engines pdflatex,lualatex,xelatex]
#                                [--jobs N] [--keep] [--only NAME]
#
# SPDX-FileCopyrightText: 2026 Frank Langbein <frank@langbein.org>
# SPDX-License-Identifier: LPPL-1.3c

import argparse
import concurrent.futures
import os
import re
import shutil
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILD = ROOT / "build" / "test"
ENGINES = {"pdflatex": "-pdf", "lualatex": "-lualatex", "xelatex": "-xelatex"}
SKIP = {".git", "build", "fonts", "local"}
ARTEFACTS = re.compile(r"\.(aux|log|pdf|out|toc|lof|lot|loa|bbl|blg|fls|fdb_latexmk|"
                       r"acn|acr|alg|glo|gls|glg|ist|nav|snm|vrb|xdv|synctex\.gz|run\.xml|bcf)$")
FALLBACK_FONTS = re.compile(r"^(CMR|CMSS|CMTT|CMMI|LMRoman|LMMono|TeXGyre|DejaVu)", re.I)
# Warnings that are allowed, as (regex, reason). Keep this empty if possible.
# (pattern, reason): warnings that are expected and say nothing is wrong.
ALLOWED_WARNINGS = [
    # unicode-math (obfuscate) after the document's mathtools, the order both
    # packages ask for: unicode-math always reports that it replaces these.
    (r"unicode-math Warning: (Using \\overbracket|I'm going to overwrite the following commands)",
     "unicode-math after mathtools"),
]
# In justified text a line holding long identifiers has few word spaces to
# stretch, so it can be loose: underfull lines whose log context shows
# typewriter text (Inconsolata) are expected there. Overfull lines are not.
JUSTIFIED_ALLOWED = r"(zi4|Inconsolata)"


@dataclass
class Job:
    name: str          # document and variant, e.g. qbook or qbook:serif-twoside-justified
    src: Path          # source directory
    stem: str          # main file without .tex
    engine: str
    options: str = ""  # replacement class options, or "" to keep the document's
    extra: dict = field(default_factory=dict)

    @property
    def dir(self):
        return BUILD / f"{self.name.replace(':', '--')}-{self.engine}"

    @property
    def log(self):
        return self.dir / f"{self.stem}.log"

    @property
    def pdf(self):
        return self.dir / f"{self.stem}.pdf"


@dataclass
class Result:
    job: Job
    ok: bool = True
    pages: int = 0
    problems: list = field(default_factory=list)
    notes: list = field(default_factory=list)


# --- what to build -------------------------------------------------------------

VARIANTS = [
    ("serif-twoside-justified", "serif,twoside,harvard,justified,parindent"),  # see JUSTIFIED_ALLOWED
    ("hacker-italic-spacing", "hacker,oneside,numeric,raggedright,onehalfspacing,italic"),
    ("serif-linespread-indent", "serif,oneside,numeric,raggedright,parindent,linespread115"),
    ("sans-twoside-wide", "sans,twoside,harvard,raggedright,fullwidth,linespread12,italic"),
]

GERMAN = r"""\documentclass{qarticle}
\usepackage[ngerman]{babel}
\title{Ein deutsches Testdokument}
\author{Test}{Test}
\begin{document}
\maketitle
\section{Anf\"uhrungszeichen und Umlaute}
Mit \texttt{babel} und \texttt{ngerman} ist \texttt{"} ein Kurzbefehl: "a, "o,
"u, "s, "`deutsche Anf\"uhrungszeichen"', Silben"-trennung und ein "|Ligatur"=bruch.
Ein gerades Anf\"uhrungszeichen schreibt man als \textquotedbl{}.
Lange W\"orter wie Donaudampfschifffahrtsgesellschaftskapit\"an oder
Rechtsschutzversicherungsgesellschaften werden nach den deutschen Mustern
getrennt, und Zahlen wie 3,14 oder 1.234.567 stehen im Text.
\end{document}
"""


# --options: each document once per class option, the option alone (the
# class defaults otherwise), with the first engine. The options are read from
# the classes' \DeclareOption lines, so a new option is swept without a
# change here. \ProcessOptions runs options in the order the class declares
# them, so an option added to a document's own would not always take effect.
SWEEP_SKIP = {"article", "book", "slides",  # qtex.sty's internal document types
              "obfuscate"}                  # needs LuaLaTeX and fonts: its own job
SWEEP_SKIP_DOC = {"qslides": {"large"}}     # 17pt: the example is written for 12pt


def declared_options(files):
    opts = []
    for f in files:
        for o in re.findall(r"\\DeclareOption\{(\w+)\}", f.read_text()):
            if o not in opts:
                opts.append(o)
    return opts


def sweep_jobs(sweep, engine):
    jobs = []
    for name, d, stem, env, files in sweep:
        for o in declared_options(files):
            if o in SWEEP_SKIP or o in SWEEP_SKIP_DOC.get(name, ()):
                continue
            jobs.append(Job(f"{name}:option-{o}", d, stem, engine, options=o, extra={"env": env}))
    return jobs


def jobs_for_repo(args):
    engines = args.engines
    jobs = []
    if (ROOT / "texmf/tex/latex/qtex/qtex.sty").exists():
        env = {"TEXINPUTS": f".:{ROOT}/texmf//:", "MISCFONTS": f".:{ROOT}/texmf/fonts/misc//:"}
        tex = ROOT / "texmf/tex/latex/qtex"
        sweep = [(n, ROOT / "examples" / n, "main", env, [tex / "qtex.sty", tex / f"{n}.cls"])
                 for n in ("qarticle", "qbook")]
        sweep.append(("qslides", ROOT / "examples/qslides", "main", env, [tex / "qslides.cls"]))
        docs = [("qarticle", "examples/qarticle", "main"), ("qbook", "examples/qbook", "main"),
                ("qslides", "examples/qslides", "main")]
        for name, d, stem in docs:
            for e in engines:
                jobs.append(Job(name, ROOT / d, stem, e, extra={"env": env}))
        if not args.quick:
            for vname, opts in VARIANTS:
                for name in ("qbook", "qarticle"):
                    for e in engines:
                        jobs.append(Job(f"{name}:{vname}", ROOT / "examples" / name, "main", e,
                                        options=opts, extra={"env": env}))
            for e in engines:
                jobs.append(Job("german", None, "german", e, extra={"env": env, "text": GERMAN}))
            if "lualatex" in engines:
                jobs.append(Job("obfuscate", ROOT / "examples/qarticle", "main", "lualatex",
                                options="obfuscate,sans,oneside,numeric,raggedright",
                                extra={"env": env, "obfuscate": True}))
    elif (ROOT / "qthesis.cls").exists():
        env = {"TEXINPUTS": ".:"}
        sweep = [("main", ROOT, "main", env, [ROOT / "qthesis.cls"]),
                 ("progress-report", ROOT, "progress-report", env, [ROOT / "qreport.cls"])]
        for stem in ["main", "progress-report"]:
            for e in engines:
                jobs.append(Job(stem, ROOT, stem, e, extra={"env": env, "cardiff": stem == "main"}))
        if not args.quick:
            for e in engines:
                jobs.append(Job("main:serif-twoside-justified", ROOT, "main", e,
                                options="serif,twoside,numeric,justified,fullwidth",
                                extra={"env": env, "cardiff": True}))
            if "lualatex" in engines:
                # No Cardiff page-number check: its digits do not extract, by design.
                jobs.append(Job("main:obfuscate", ROOT, "main", "lualatex", options="+obfuscate",
                                extra={"env": env, "obfuscate": True}))
                jobs.append(Job("progress-report:obfuscate", ROOT, "progress-report", "lualatex",
                                options="+obfuscate", extra={"env": env, "obfuscate": True}))
    elif (ROOT / "qdissertation.cls").exists():
        env = {"TEXINPUTS": ".:"}
        sweep = [("main", ROOT, "main", env, [ROOT / "qdissertation.cls"]),
                 ("plan", ROOT, "plan", env, [ROOT / "qproposal.cls"])]
        for stem in ["main", "plan"]:
            for e in engines:
                jobs.append(Job(stem, ROOT, stem, e, extra={"env": env}))
        if not args.quick:
            for e in engines:
                jobs.append(Job("main:serif-twoside-justified", ROOT, "main", e,
                                options="serif,twoside,numeric,justified,fullwidth",
                                extra={"env": env}))
            if "lualatex" in engines:
                for stem in ["main", "plan"]:
                    jobs.append(Job(f"{stem}:obfuscate", ROOT, stem, "lualatex", options="+obfuscate",
                                    extra={"env": env, "obfuscate": True}))
    else:
        sys.exit("test.py: not in tex-qtex, tex-qthesis or tex-qdissertation")
    if args.options:
        jobs += sweep_jobs(sweep, engines[0])
    if args.only:
        jobs = [j for j in jobs if j.name.split(":")[0] == args.only or j.name == args.only]
    return jobs


# --- the two example copies (tex-qtex) --------------------------------------------

# examples/qarticle/content is examples/qbook/content one level down: these
# turn the book's text into the article's. Anything else that differs is
# drift between two copies meant to say the same.
BOOK_TO_ARTICLE = [
    (r"\\subsection\{", r"\\subsubsection{"), (r"\\section\{", r"\\subsection{"),
    (r"\\chapter\{", r"\\section{"),
    (r"\b(label|cref|Cref|ref|pageref)\{ch:", r"\1{sec:"),
    (r"\bThis chapter\b", "This section"), (r"\bthis chapter\b", "this section"),
    (r"on through the chapter\.", "on through the document."),
    (r"of acronyms in the front matter", "of acronyms in the end"),
]


def check_example_copies():
    book, article = ROOT / "examples/qbook/content", ROOT / "examples/qarticle/content"
    if not book.is_dir():
        return []
    problems = []
    names = sorted({p.name for p in book.glob("*.tex")} | {p.name for p in article.glob("*.tex")})
    for name in names:
        b, a = book / name, article / name
        if not (b.exists() and a.exists()):
            problems.append(f"{name}: only in {'qbook' if b.exists() else 'qarticle'}")
            continue
        text = b.read_text()
        for pat, rep in BOOK_TO_ARTICLE:
            text = re.sub(pat, rep, text)
        want, have = text.splitlines(), a.read_text().splitlines()
        if want != have:
            i = next((i for i, (x, y) in enumerate(zip(want, have)) if x != y), min(len(want), len(have)))
            problems.append(f"{name}: differs from the qbook copy at line {i + 1}")
    return problems


# --- building ------------------------------------------------------------------

def copy_source(src, dst):
    for p in src.iterdir():
        if p.name in SKIP or ARTEFACTS.search(p.name):
            continue
        if p.is_dir():
            shutil.copytree(p, dst / p.name, ignore=shutil.ignore_patterns("*.aux", "*.log", "*.pdf"))
        else:
            shutil.copy2(p, dst / p.name)


def set_options(tex, options):
    """Set the class options; options starting with "+" are added to the document's own."""
    text = tex.read_text()

    def repl(m):
        opts = options[1:] + "," + m.group(1) if options.startswith("+") else options
        return f"\\documentclass[{opts}]{{{m.group(2)}}}"
    new, n = re.subn(r"^\\documentclass\[([^\]]*)\]\{(\w+)\}", repl, text, count=1, flags=re.M)
    if n != 1:
        raise RuntimeError(f"no \\documentclass[...] line in {tex}")
    tex.write_text(new)


def run(cmd, cwd, env, timeout=900):
    return subprocess.run(cmd, cwd=cwd, env=env, stdout=subprocess.DEVNULL,
                          stderr=subprocess.DEVNULL, timeout=timeout).returncode


def build(job, obf_fonts):
    d = job.dir
    if d.exists():
        shutil.rmtree(d)
    d.mkdir(parents=True)
    if job.src is not None:
        copy_source(job.src, d)
    else:
        (d / f"{job.stem}.tex").write_text(job.extra["text"])
    if job.options:
        set_options(d / f"{job.stem}.tex", job.options)
    if job.extra.get("obfuscate"):
        shutil.copytree(obf_fonts, d / "fonts")
    env = dict(os.environ, **job.extra.get("env", {}))
    latexmk = ["latexmk", ENGINES[job.engine], "-interaction=nonstopmode", "-f", job.stem]
    run(latexmk, d, env)
    if any((d / f"{job.stem}.{x}").exists() for x in ("glo", "acn")):
        run(["makeglossaries", job.stem], d, env)
        run(latexmk[:1] + ["-g"] + latexmk[1:], d, env)


# --- checking ------------------------------------------------------------------

def log_lines(path):
    return path.read_text(errors="replace").splitlines() if path.exists() else []


def check(job):
    r = Result(job)
    lines = log_lines(job.log)
    if not lines or not job.pdf.exists():
        r.ok = False
        r.problems.append("no log or no PDF")
        return r
    for i, l in enumerate(lines):
        if l.startswith("! "):
            r.problems.append("error: " + l[2:])
        elif re.search(r"\bWarning\b", l) and not l.startswith(" "):
            text = l + " " + (lines[i + 1].strip() if i + 1 < len(lines) else "")
            if not any(re.search(p, text) for p, _ in ALLOWED_WARNINGS):
                r.problems.append("warning: " + text[:160])
        elif re.match(r"(Over|Under)full \\[hv]box", l):
            context = " ".join(lines[i + 1:i + 4])
            if ("justified" in job.options and l.startswith("Underfull \\hbox")
                    and re.search(JUSTIFIED_ALLOWED, context)):
                r.notes.append("expected in justified text: " + l[:80])
                continue
            r.problems.append(l[:120])
        elif "Missing character" in l:
            r.problems.append(l[:120])
    for l in log_lines(job.log.with_suffix(".blg")):
        if re.match(r"\(There (was|were) \d+ error", l) or l.startswith("I was expecting"):
            r.problems.append("bibtex: " + l[:120])
    info = subprocess.run(["pdfinfo", str(job.pdf)], capture_output=True, text=True).stdout
    m = re.search(r"^Pages:\s+(\d+)", info, re.M)
    r.pages = int(m.group(1)) if m else 0
    fonts = subprocess.run(["pdffonts", str(job.pdf)], capture_output=True, text=True).stdout.splitlines()[2:]
    names = {re.sub(r"^[A-Z]{6}\+", "", f.split()[0]) for f in fonts if f.strip()}
    bad = sorted(n for n in names if FALLBACK_FONTS.match(n))
    if bad:
        r.problems.append("fallback fonts: " + ", ".join(bad))
    labels = page_labels(job.pdf)
    dups = sorted({x for x in labels if labels.count(x) > 1})
    # Beamer gives every overlay of a frame the frame's number.
    if dups and job.name.split(":")[0] != "qslides":
        r.problems.append("duplicate page labels: " + ", ".join(dups[:10]))
    if job.extra.get("cardiff"):
        missing = [i + 1 for i, lab in enumerate(labels) if i > 0 and not header_has(job.pdf, i + 1, lab)]
        if missing:
            r.problems.append(f"pages without their number (Cardiff 6.4): {missing[:10]}")
    if job.extra.get("obfuscate"):
        text = subprocess.run(["pdftotext", str(job.pdf), "-"], capture_output=True, text=True).stdout
        if len(re.findall(r"\bthe\b", text)) > 5:
            r.problems.append("text is readable: not obfuscated")
    r.ok = not r.problems
    return r


def page_labels(pdf):
    try:
        import pypdf
        return list(pypdf.PdfReader(str(pdf)).page_labels)
    except Exception:
        return []


def header_has(pdf, page, label):
    t = subprocess.run(["pdftotext", "-layout", "-f", str(page), "-l", str(page), str(pdf), "-"],
                       capture_output=True, text=True).stdout
    head = [l for l in t.splitlines() if l.strip()][:3]
    return any(re.search(r"(^|\s)" + re.escape(label) + r"(\s|$)", h) for h in head)


NORMALISE = [("\ufb00", "ff"), ("\ufb01", "fi"), ("\ufb02", "fl"), ("\ufb03", "ffi"),
             ("\ufb04", "ffl"), ("\u00ad", "-"), ("\u2010", "-"), ("\u2011", "-"),
             ("\u2026", "..."),
             ("\u02bc", "\u2019"), ("\u02bb", "\u2018"), ("\u03bc", "\u00b5")]


def page_lines(pdf, n):
    out = []
    for p in range(1, n + 1):
        t = subprocess.run(["pdftotext", "-layout", "-f", str(p), "-l", str(p), str(pdf), "-"],
                           capture_output=True, text=True).stdout
        for a, b in NORMALISE:
            t = t.replace(a, b)
        out.append([re.sub(r"\s+", " ", l).strip().lower() for l in t.lower().splitlines() if l.strip()])
    return out


def compare_engines(results):
    """Same page count on every engine; lines that break differently, as notes."""
    by_name = {}
    for r in results:
        by_name.setdefault(r.job.name, {})[r.job.engine] = r
    for name, rs in by_name.items():
        pages = {e: r.pages for e, r in rs.items() if r.pages}
        if len(set(pages.values())) > 1:
            for r in rs.values():
                r.problems.append(f"page counts differ between engines: {pages}")
                r.ok = False
        base = rs.get("pdflatex")
        if not base or not base.pages:
            continue
        a = page_lines(base.job.pdf, base.pages)
        for e, r in rs.items():
            if e == "pdflatex" or not r.pages or r.pages != base.pages:
                continue
            b = page_lines(r.job.pdf, r.pages)
            diff = [i + 1 for i in range(len(a)) if a[i] != b[i]]
            if diff:
                r.notes.append(f"lines differ from pdflatex on pages {diff[:12]}{' ...' if len(diff) > 12 else ''}")


# --- main ----------------------------------------------------------------------

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--quick", action="store_true", help="documents only, no option variants or special tests")
    ap.add_argument("--engines", default="pdflatex,lualatex,xelatex")
    ap.add_argument("--jobs", type=int, default=max(1, (os.cpu_count() or 2) // 2))
    ap.add_argument("--keep", action="store_true", help="keep build/test after a successful run")
    ap.add_argument("--only", help="build only this document (name before any ':')")
    ap.add_argument("--options", action="store_true",
                    help="also build each document once per class option, with the first engine")
    args = ap.parse_args()
    args.engines = [e for e in args.engines.split(",") if e]
    jobs = jobs_for_repo(args)
    copies = [] if args.only else check_example_copies()
    for p in copies:
        print(f"FAIL example copies: {p}")
    BUILD.mkdir(parents=True, exist_ok=True)
    obf_fonts = None
    if any(j.extra.get("obfuscate") for j in jobs):
        obf_fonts = BUILD / "obfuscation-fonts"
        if obf_fonts.exists():
            shutil.rmtree(obf_fonts)
        subprocess.run(["make", "-s", "hacker-font", f"OBF_OUT_DIR={obf_fonts}", "SEED=1"], cwd=ROOT,
                       check=True, stdout=subprocess.DEVNULL)
    print(f"test: {len(jobs)} builds, {args.jobs} at a time, in {BUILD.relative_to(ROOT)}")
    with concurrent.futures.ThreadPoolExecutor(args.jobs) as pool:
        futures = {pool.submit(build, j, obf_fonts): j for j in jobs}
        for f in concurrent.futures.as_completed(futures):
            f.result()
            j = futures[f]
            print(f"  built {j.name} ({j.engine})", flush=True)
    results = [check(j) for j in jobs]
    compare_engines(results)
    failed = [r for r in results if not r.ok]
    print()
    for r in results:
        status = "ok  " if r.ok else "FAIL"
        print(f"{status} {r.job.name:42} {r.job.engine:9} {r.pages:4} pages")
        for p in r.problems[:8]:
            print(f"       {p}")
        if len(r.problems) > 8:
            print(f"       ... {len(r.problems) - 8} more")
        for n in r.notes:
            print(f"       note: {n}")
    print(f"\n{len(results) - len(failed)} of {len(results)} builds passed.")
    if copies:
        print(f"The example copies differ ({len(copies)} files): see the top of this report.")
    if not failed and not copies and not args.keep:
        shutil.rmtree(BUILD)
        try:
            BUILD.parent.rmdir()
        except OSError:
            pass
    return 1 if failed or copies else 0


if __name__ == "__main__":
    sys.exit(main())
