#!/usr/bin/env python3
"""Pile the commit messages of a Threadbare branch into a pull request description.

Each commit becomes a section, oldest first: its first line as a "###" heading,
followed by its body as written, except for the "Co-Authored-By:" lines. Those
are gathered at the end of the description, after a "----" separator, without
repeating any.

The result is printed and, when wl-copy is available, also copied to the
clipboard as plain text, ready to paste in the pull request.

The commits are the ones in HEAD that are not in the base, origin/main by
default. Uncommitted changes are not included, so a warning is shown if there
are any.
"""

import argparse
import re
import shutil
import subprocess
import sys

# A whole co-author line, with the line breaks after it.
CO_AUTHOR_LINE = re.compile(r"^(co-authored-by:.*)(?:\n+|\Z)", re.IGNORECASE | re.MULTILINE)


def git(repo: str, *args: str) -> str:
    result = subprocess.run(
        ["git", "-C", repo, *args], capture_output=True, text=True, check=False
    )
    if result.returncode != 0:
        sys.exit(result.stderr.strip() or f"git {' '.join(args)} failed")
    return result.stdout


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("repo", help="the Threadbare repository")
    parser.add_argument(
        "base", nargs="?", default="origin/main", help="the base branch (default: origin/main)"
    )
    parser.add_argument("--no-copy", action="store_true", help="only print, don't copy")
    args = parser.parse_args()

    # So the base is up to date and commits merged meanwhile are not listed.
    subprocess.run(["git", "-C", args.repo, "fetch", "-q", "origin"], check=False)

    if git(args.repo, "status", "--porcelain", "--untracked-files=no").strip():
        print("Note: there are uncommitted changes, which are not included.", file=sys.stderr)

    commits = git(args.repo, "rev-list", "--reverse", f"{args.base}..HEAD").split()
    if not commits:
        sys.exit(f"No commits in HEAD that are not in {args.base}.")

    sections = []
    # The key ignores case, so "Co-authored-by" and "Co-Authored-By" are the same.
    co_authors: dict[str, str] = {}
    for commit in commits:
        message = git(args.repo, "log", "-1", "--format=%B", commit).strip("\n")
        title, _, body = message.partition("\n")
        for line in CO_AUTHOR_LINE.findall(body):
            co_authors.setdefault(line.strip().lower(), line.strip())
        body = CO_AUTHOR_LINE.sub("", body)
        section = "### " + title
        if body.strip():
            section += "\n\n" + body.strip("\n")
        sections.append(section)
    if co_authors:
        sections.append("----\n\n" + "\n".join(co_authors.values()))
    description = "\n\n".join(sections) + "\n"

    print(description, end="")
    if not args.no_copy and shutil.which("wl-copy"):
        subprocess.run(["wl-copy", "--type", "text/plain"], input=description, text=True, check=True)
        print(f"\nCopied the description of {len(commits)} commits to the clipboard.", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
