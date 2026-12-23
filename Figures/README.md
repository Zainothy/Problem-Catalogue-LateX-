# Figure Development Environment

This folder is the source-driven figure workspace for the LaTeX hub. It is for
mathematical, physics, topology, graph theory, and Python-generated figures that
need to work in both Obsidian and LaTeX.

The core idea is:

```text
figure source
  -> LaTeX Workshop preview while editing
  -> FDE build when ready
  -> figure.pdf + figure.svg beside the source
  -> same output usable in Obsidian, LaTeX, Git, and GitHub Pages
```

You normally edit `figure.tex`. If the figure is data-driven, you also edit
`figure.py`. You do not author figures inside Obsidian.

## Quick Start

Open the workspace:

```text
Figure-Development.code-workspace
```

Create a new figure:

```powershell
.\Figures\common\new-figure.ps1 -Category mechanics -Name central-force -Template vector-diagram
```

Then:

1. Open the new `figure.tex`.
2. Edit and save normally. LaTeX Workshop handles PDF preview.
3. When the figure is ready, run `FDE: current figure PDF+SVG` from LaTeX Workshop recipes, or run the VSCode task `Figure: Build PDF+SVG for current figure`.
4. Embed the generated SVG in Obsidian:

```markdown
![[Figures/mechanics/central-force/figure.svg]]
```

5. Include the generated PDF in LaTeX:

```tex
\includegraphics[width=0.8\linewidth]{Figures/mechanics/central-force/figure.pdf}
```

That is the daily workflow.

## What To Edit

Each figure lives in its own directory.

```text
Figures/
  mechanics/
    pendulum/
      figure.tex
      figure.py
      pendulum.csv
      figure.pdf
      figure.svg
      figure.png
      README.md
```

Usual editing targets:

- `figure.tex`: main TikZ, PGFPlots, tikz-cd, or inclusion source
- `figure.py`: optional data generator
- `.csv`: generated or curated data used by `figure.tex`
- `README.md`: short notes about what the figure represents

Generated outputs:

- `figure.pdf`: best for LaTeX inclusion
- `figure.svg`: best for Obsidian embedding
- `figure.png`: optional fallback/export format
- `build/`: ignored build cache

## Folder Layout

```text
Figures/
  common/       shared style file and automation helpers
  templates/    copy-ready figure starting points
  mechanics/    physics, mechanics, dynamics, statics
  geometry/     Euclidean, analytic, and vector geometry
  topology/     topology and schematic spaces
  graphs/       graph theory and discrete structures
  python/       computed/data-driven figures
  geogebra/     GeoGebra constructions and exported SVGs
```

Use categories loosely. If a figure belongs in more than one topic, put it where
you expect to look for it first.

## VSCode Workflow

This workspace is deliberately built around your existing VSCode setup:

- LaTeX Workshop is the normal editing and preview tool.
- The default LaTeX Workshop recipe is still `latexmk`.
- The optional figure recipe is `FDE: current figure PDF+SVG`.
- The template directories are plain source directories. They do not contain
  per-template scripts.

### Normal Edit-Preview Loop

1. Open `figure.tex`.
2. Edit.
3. Save.
4. Let LaTeX Workshop build and refresh the PDF preview.
5. Use SyncTeX as usual.

This is the fast loop. It is for authoring.

### Final Figure Build

When the figure is ready for Obsidian or LaTeX inclusion, run one of:

- LaTeX Workshop recipe: `FDE: current figure PDF+SVG`
- VSCode task: `Figure: Build PDF+SVG for current figure`
- PowerShell:

```powershell
.\Figures\common\build-figure.ps1 -FigureDir .\Figures\mechanics\pendulum
```

The FDE build:

1. Finds the nearest parent directory containing `figure.tex`.
2. Runs `figure.py` first, if present.
3. Builds `figure.tex` with `latexmk`.
4. Writes LaTeX auxiliary files into `build/`.
5. Copies `build/figure.pdf` to `figure.pdf`.
6. Converts `figure.pdf` to `figure.svg`.
7. Creates `figure.png` if Inkscape or ImageMagick is installed.

### VSCode Tasks

Available tasks:

- `Figure: Build PDF+SVG for current figure`
- `Figure: Clean current figure`
- `FDE: Build all figures`
- `FDE: Diagnose current figure`
- `FDE: Diagnose workspace`
- `Figure: Open SVG/PDF preview`
- `Figure: New from template`
- `GeoGebra: Copy latest exported SVG here`

Run tasks through:

```text
Terminal > Run Task...
```

or the command palette:

```text
Tasks: Run Task
```

### Suggested Shortcuts

VSCode stores keybindings globally, not in the workspace. A sample file is here:

```text
.vscode/keybindings.sample.json
```

Suggested split:

- `Ctrl+Alt+L`: LaTeX Workshop build
- `Ctrl+Alt+F`: full FDE figure build, including SVG export
- `Ctrl+Alt+C`: LaTeX Workshop clean
- `Ctrl+Alt+V`: LaTeX Workshop PDF view
- `Ctrl+Alt+Shift+V`: open exported SVG/PDF
- `Ctrl+Alt+D`: run FDE diagnostics

### Diagnose The Workspace

If VSCode does not behave as expected, run:

```text
FDE: Diagnose current figure
```

Run it while a `figure.tex` file is open. If you only want to check the global
workspace setup, run `FDE: Diagnose workspace` instead. The diagnostic checks:

- whether the workspace files are present
- whether the current figure directory can be found
- whether `latexmk`, `pdflatex`, `dvisvgm`, Python, and optional converters are available
- whether the current figure already has `figure.pdf` and `figure.svg`

This is the fastest way to separate a real missing dependency from a VSCode
configuration issue.

### Build Everything

To rebuild every figure in the workspace, run:

```text
FDE: Build all figures
```

or from PowerShell:

```powershell
.\Figures\common\build-all-figures.ps1
```

This walks `Figures/`, finds every `figure.tex`, runs the same FDE build for
each figure, and reports failures at the end. It is useful before a big commit
or before pushing changes to GitHub.

## Templates

Templates live in:

```text
Figures/templates/
```

Current templates:

- `standalone-tikz`
- `pgfplots-graph`
- `free-body-diagram`
- `euclidean-geometry`
- `topology`
- `commutative-diagram`
- `vector-diagram`
- `graph-theory`
- `coordinate-axes`
- `phase-portrait`

Create from a template:

```powershell
.\Figures\common\new-figure.ps1 -Category geometry -Name triangle-angle -Template euclidean-geometry
```

Then edit:

```text
Figures/geometry/triangle-angle/figure.tex
```

Template figures are intentionally small. They are starting points, not a
framework.

## Shared Figure Style

Common TikZ and PGFPlots styles are in:

```text
Figures/common/fde.sty
```

Most figure sources include it with a relative input:

```tex
\input{../../common/fde.sty}
```

Useful shared styles include:

- `fdeLine`
- `fdeThin`
- `fdeGuide`
- `fdeAxis`
- `fdeVector`
- `fdeForce`
- `fdeBrace`
- `fdeNode`
- `fdePoint`
- `fdeLabel`
- `fdeSmallLabel`
- `fdePlot` for PGFPlots axes

Example:

```tex
\draw[fdeAxis] (-3,0) -- (3,0) node[right] {$x$};
\draw[fdeVector] (0,0) -- (2,1) node[midway, above] {$\vec v$};
```

## Python-Generated Figures

Use Python when the figure depends on computed data.

Pattern:

```text
figure.py
  -> data.csv
  -> figure.tex imports data.csv
  -> figure.pdf
  -> figure.svg
```

If `figure.py` exists in the figure directory, the FDE build runs it before
LaTeX. If `figure.py` does not exist but exactly one `.py` file exists, that file
is run instead.

Minimal PGFPlots CSV import:

```tex
\addplot[fdeBlue, thick] table[x=x, y=y, col sep=comma] {data.csv};
```

Example directories:

```text
Figures/mechanics/pendulum/
Figures/python/csv-driven-plot/
```

Python output files such as CSVs should be committed if they are needed for
reproducible builds or GitHub display.

## GeoGebra Workflow

GeoGebra command-line SVG export is not reliable enough on Windows to make it
the default. Use GeoGebra manually for construction and let the FDE copy the
exported SVG into place.

Recommended workflow:

1. Create a figure directory under `Figures/geogebra/`.
2. Keep the `.ggb` file in that directory.
3. Export from GeoGebra:

```text
File > Export > Graphics View as SVG
```

4. Save to Downloads or directly to the figure directory.
5. Run the VSCode task:

```text
GeoGebra: Copy latest exported SVG here
```

The task copies the newest SVG in Downloads to:

```text
figure.svg
```

If the export is somewhere else:

```powershell
.\Figures\common\copy-geogebra-export.ps1 -FigureDir .\Figures\geogebra\my-construction -SourceSvg C:\path\export.svg
```

For LaTeX, either include the SVG with the `svg` package or export/copy a PDF
from GeoGebra as `figure.pdf`.

## Obsidian Usage

Obsidian should consume the built SVG only.

Example:

```markdown
![[Figures/mechanics/pendulum/figure.svg]]
```

Do not duplicate TikZ or Python source into Obsidian. Keep the source in
`Figures/`; keep notes in Obsidian.

Good pattern in notes:

```markdown
Small-angle pendulum approximation:

![[Figures/mechanics/pendulum/figure.svg]]
```

If Obsidian cannot see the figure path, use one of these arrangements:

- Put this repository inside the Obsidian vault.
- Put `Figures/` inside the vault.
- Symlink `Figures/` into the vault.

## LaTeX Usage

The most robust path is to include the generated PDF:

```tex
\usepackage{graphicx}
```

```tex
\begin{figure}[htbp]
  \centering
  \includegraphics[width=0.8\linewidth]{Figures/mechanics/pendulum/figure.pdf}
  \caption{Small-angle pendulum model.}
  \label{fig:pendulum}
\end{figure}
```

SVG inclusion is possible:

```tex
\usepackage{svg}
```

```tex
\includesvg[width=0.8\linewidth]{Figures/mechanics/pendulum/figure}
```

For the GitHub Actions workflow, PDF inclusion is safer than SVG inclusion
because `\includesvg` often requires Inkscape and shell-escape support.

## Git And GitHub Pages

Commit source and final outputs.

Track:

- `figure.tex`
- `figure.py`
- required `.csv` or data files
- `.ggb` GeoGebra source
- `figure.pdf`
- `figure.svg`
- useful `figure.png`
- per-figure `README.md`

Ignore:

- `build/`
- `*.aux`
- `*.log`
- `*.fls`
- `*.fdb_latexmk`
- `*.synctex.gz`

The GitHub Pages workflow publishes final figure artifacts only:

```text
figure.svg
figure.pdf
figure.png
```

It does not publish:

```text
figure.tex
figure.py
build/
```

The main document rebuilds when these change:

- `document.tex`
- `references.bib`
- `references_zotero.bib`
- `Images/**`
- `Figures/**/*.pdf`

SVG-only changes are still published to Pages, but they do not force a main PDF
rebuild. This keeps deployment quick while keeping figures available online.

## Cleaning

Clean the current figure through the VSCode task:

```text
Figure: Clean current figure
```

or from PowerShell:

```powershell
.\Figures\common\build-figure.ps1 -FigureDir .\Figures\mechanics\pendulum -Clean
```

This removes the figure's `build/` directory and auxiliary files. It does not
delete `figure.tex`, `figure.py`, `figure.pdf`, `figure.svg`, or `figure.png`.

## Previewing

LaTeX Workshop previews the PDF during editing.

To open the final exported artifact, run:

```text
Figure: Open SVG/PDF preview
```

The preview helper opens `figure.svg` if present, otherwise `figure.pdf`.

## Troubleshooting

### LaTeX Workshop Builds But No SVG Appears

LaTeX Workshop's default `latexmk` recipe only builds the PDF preview. Run:

```text
FDE: current figure PDF+SVG
```

or:

```text
Figure: Build PDF+SVG for current figure
```

### SVG Conversion Fails

The builder tries converters in this order:

1. `pdf2svg`
2. `dvisvgm`
3. Inkscape

MiKTeX usually provides `dvisvgm`, which is enough for this workflow. For PNG
export, install Inkscape or ImageMagick.

### PNG Is Not Created

PNG export is optional. Install one of:

- Inkscape
- ImageMagick

Then rerun the FDE build.

### Python Data Does Not Update

Make sure the generator is named:

```text
figure.py
```

or that it is the only `.py` file in the figure directory. The FDE build runs
the Python generator before LaTeX.

### Obsidian Shows A Broken Image

Check:

- `figure.svg` exists.
- Obsidian can see the `Figures/` path.
- The embed path matches the vault-relative path.

Example:

```markdown
![[Figures/mechanics/pendulum/figure.svg]]
```

### GitHub Page Does Not Show A New Figure

Check that the final output was committed:

```text
figure.svg
figure.pdf
```

GitHub Pages publishes generated artifacts from the repository. It does not
build every figure from source on GitHub.

### Main Document Does Not Rebuild After A Figure Change

The workflow rebuilds the main PDF when `figure.pdf` changes. If you only
changed `figure.svg`, Pages will update the SVG but the main PDF will not
recompile. Run the FDE build and commit the updated `figure.pdf` if the main
document needs the new figure.

## Recommended Habits

- Keep each figure small and self-contained.
- Use `figure.tex` as the source of truth for TikZ/PGFPlots.
- Use `figure.py` only for computation or data generation.
- Commit final `figure.svg` and `figure.pdf`.
- Prefer `figure.pdf` in LaTeX and `figure.svg` in Obsidian.
- Keep old bitmap-only assets in `Images/`.
- Use `Figures/` for source-driven diagrams.
- Add a short per-figure `README.md` when the construction is non-obvious.

## Tooling Notes

Current local setup supports:

- VSCode
- LaTeX Workshop
- MiKTeX
- `latexmk`
- `pdflatex`
- `dvisvgm`
- Python
- ChkTeX
- lacheck
- `latexindent`

Useful optional tools:

- `pdf2svg`: fast PDF-to-SVG conversion
- Inkscape: SVG inspection and PNG export
- ImageMagick: PNG export fallback
- LTEX or Code Spell Checker: prose and label spelling
- Rainbow CSV: easier inspection of generated data

References:

- TikZ/PGF manual: <https://tikz.dev/>
- LaTeX Workshop: <https://marketplace.visualstudio.com/items?itemName=James-Yu.latex-workshop>
- Tectonic: <https://tectonic-typesetting.github.io/>
- Typst for LaTeX users: <https://typst.app/docs/guides/for-latex-users/>
- CeTZ: <https://typst.app/universe/package/cetz/>
