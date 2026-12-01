#!/usr/bin/env python3
"""Print the fold vectors in MicronFoldTests.swift, read from NomadNet 1.5.1.

Each page runs through NomadNet's `markup_to_attrmaps` (MicronParser.py:106-166), which
records each row's section depth in `row_levels`. The section of each collapsible heading
comes from the loop in `Browser.init_folds` (Browser.py:1139-1146), copied here because it
is a method of a running browser.

`ensure_selected_styles`, `make_style` and the fold glyphs need a running app, so they are
stubbed, as scripts/micron-reference-vectors.py does. Styles don't change rows or levels.

Python rows have no anchor markers, so the Swift test drops `.anchor` nodes before it
compares. Run it with reticulum-interop's venv and the NomadNet checkout on the path:

    PYTHONPATH=../../reference_implementations/nomadnet \\
        ../../reticulum-interop/.venv/bin/python scripts/micron-fold-vectors.py
"""
import json

import nomadnet
import nomadnet.ui.textui.MicronParser as MP


class StubApp:
    """The attributes of NomadNetworkApp that MicronParser reads."""

    class ui:
        colormode = 2**24
        glyphs = {}


nomadnet.NomadNetworkApp.get_shared_instance = staticmethod(lambda: StubApp)
MP.ensure_selected_styles = lambda: setattr(MP, "SELECTED_STYLES", MP.STYLES_DARK)
MP.make_style = lambda state: None

PAGES = [
    "`+>Open\nx\ny",
    "`->Closed\nx\ny",
    "`->A\nx\n>B\ny",
    "`->A\nx\n>>Deeper\ny\n>C\nz",
    "`->>A\nx\n>B\ny",
    "`->A\nx\n<y\nz",
    "`->A\nx\n<\n\n-\ny",
    "`->>A\nx\n>\ny",
    "`->A\nx\n`:here\ny\n>B",
    "`->A\nx\n`:b\n>B\ny",
    "`->A\n`->>B\nx\n>>C\ny\n>D",
]


def vector(markup):
    attrmaps = MP.markup_to_attrmaps(markup)
    header_levels = getattr(attrmaps, "header_levels", {})
    row_levels = getattr(attrmaps, "row_levels", {})
    collapsibles = getattr(attrmaps, "collapsibles", {})
    n = len(attrmaps)
    sections = []
    for idx in sorted(collapsibles):
        depth = header_levels.get(idx, 1)
        end = n
        for i in range(idx + 1, n):
            if row_levels.get(i, depth) < depth or (
                i in header_levels and header_levels.get(i, 1) <= depth
            ):
                end = i
                break
        sections.append(f"{idx}: {idx + 1}..<{end}")
    levels = ", ".join(str(row_levels[i]) for i in range(n))
    return f"    ({json.dumps(markup)}, [{levels}], [{', '.join(sections)}]),"


for page in PAGES:
    print(vector(page))
