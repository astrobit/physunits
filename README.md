# physunits
A LaTeX package that provides macros for SI, cgs, astronomical, imperial,
US customary, and historical units.

The current release is available from CTAN (https://ctan.org/pkg/physunits)
and from GitHub (https://github.com/astrobit/physunits). This repository also
holds the current development version. Please report bugs at
https://github.com/astrobit/physunits/issues.

# License
Copyright (C) 2020-2026 by Brian W. Mulligan <b.w.mulligan@txstate.edu>
-----------------------------------------------------------

This file may be distributed and/or modified under the conditions of
the LaTeX Project Public License, either version 1.3c of this license
or (at your option) any later version. The latest version of this
license is in:

https://www.latex-project.org/lppl.txt

and version 1.3c or later is part of all distributions of LaTeX
version 2006/05/20 or later.

# Dependencies
- A LaTeX format dated 2020-10-01 or later
- `l3keys2e` (only with a format older than 2022-06-01)
- `iftex` and `graphicx`
- `unicode-math` (only with XeLaTeX, or LuaLaTeX in PDF mode)
- `amstext` (only in DVI mode, with `latex` or `dvilualatex`)

# Build Dependencies
- A LaTeX distribution with `xelatex` and `makeindex`. The makefile assumes you have TeX Live.
- `latexmk` (optional). If it is installed, the makefile uses it to run XeLaTeX and makeindex only as often as needed; otherwise it runs them directly.
- The `amssymb` and `hyperref` packages
- GNU `make`

# Files
```
    README.md               This file.
    README.dist.md          A readme file suitable for distribution.
    CHANGELOG.md            List of changes
    CHANGELOG.dist.md       A list of changes suitable for distribution.
    physunits.ins           The installer file
    physunits.dtx           The package code and documentation
    physunits-test.tex      Test document (not part of the distribution)
    makefile                GNU makefile to create and install the package
    makefile.dist           A makefile suitable for distribution.
```

# Distributable Files
The following distributable files can be created as described below.
```
    physunits.tar.gz        Tarball containing the package, documentation,
                            and the distribution README
    physunits.zip           Zip file containing the package, documentation,
                            and the distribution README
```
Each distributable file contains the following:
```
    makefile                GNU makefile to simplify building and installation on Linux (from makefile.dist)
    README.md               The distribution readme (from README.dist.md)
    CHANGELOG.md            List of changes (from CHANGELOG.dist.md)
    physunits.ins           The installer file
    physunits.dtx           The package code and documentation
    physunits.pdf           The package user manual
```
## Building
### Linux / Mac
1. `make` to generate the package. It uses `latexmk` if it is installed; `make LATEXMK=` builds without it.
### Windows or if make doesn't work

Instructions that may help on Windows can be found at [this post on StackExchange](https://tex.stackexchange.com/questions/369921/loading-packages-with-ins-and-dtx-files).
1. Run `latex` on `physunits.ins`
1. Run `pdflatex` or `xelatex` on `physunits.dtx`
1. Run `pdflatex` or `xelatex` on `physunits.dtx` again so the page numbers are final
1. Run `makeindex -s gind.ist -o physunits.ind physunits.idx`
1. Run `makeindex -s gglo.ist -o physunits.gls physunits.glo`
1. Run `pdflatex` or `xelatex` on `physunits.dtx` to add the index and change log

## Testing
`physunits-test.tex` tests the package in five parts:
1. every prefix command, with a few kinds of unit;
1. every separator form (the default, a blank one, `\pThinSpace`,
`\pMediumSpace`, `\pThickSpace`, `\pFullSpace`, `~`, `\nobreakspace`, `\,`
and `\ `), with each kind of unit (ordinary, degree and variable), and the
width of each space;
1. exponents equal to 1 (such as `1`, `+1`, `1.0`, `1,0`) and 0, and other
exponents, with each kind of unit, with the defaults and with each of
`hide-exponent-one`, `hide-exponent-zero` and `exponent-decimal-comma` turned
off;
1. every unit, with one example of each combination of its optional
arguments (for example `\meter`, `\meter[\kilo]`, `\meter[][2]`,
`\meter[\kilo][2][\pThinSpace]`);
1. each value of the options that change a unit's symbol, with the units each
option affects.

The units and their arguments in part 4 are read from the package, so new
units are included automatically; the option table in part 5 is kept by hand.
The result is about 20 landscape pages.

### Linux / Mac
1. `make test` builds `physunits.sty` if needed, then `physunits-test.pdf`
with XeLaTeX (using `latexmk` if it is installed). The build takes a few
seconds.

### Windows or if make doesn't work
1. Run `latex` on `physunits.ins`
1. Run `xelatex` on `physunits-test.tex`

An error in any unit stops the build. The summary at the end gives the number
of cases, the widest result, any result wider than its table cell (also drawn
in red), and any command that was not tested; the same counts are written to
the log file. To find a unit in the PDF, search for its name (e.g. `\meter`).

## Creating distributions

### Linux / Mac
To create a distribution on Linux (or Mac):
1. Build the package as described above.
1. `make dist` to generate the distributable tarball and zip file

### Windows or if make doesn't work
1. Build the package as described above.
1. Create a directory named `physunits`
1. Copy `physunits.ins`, `physunits.dtx`, and `physunits.pdf` into the directory
1. Copy `README.dist.md` into the directory as `README.md`
1. Copy `CHANGELOG.dist.md` into the directory as `CHANGELOG.md`
1. Copy `makefile.dist` into the directory as `makefile`
1. Create a `.zip` file from the directory.

# Installation
## Linux (and Mac)
### For a single project
1. Build the package as described above.
1. Copy `physunits.sty` into your project, where your `.tex` files are located.
### For all users and projects
1. Build the package as described above.
1. `sudo make localinstall` to install the package into `TEXMFLOCAL`. Build first without `sudo` so the generated files are not owned by root.


## Windows or if the above doesn't work for Linux/Mac
1. Build the package as described above.
1. Instructions that may help on Windows can be found at [this post on StackExchange](https://tex.stackexchange.com/questions/369921/loading-packages-with-ins-and-dtx-files).
1. Figure out where your LaTeX local packages are installed.
1. Create a directory named `physunits` in that location.
1. Copy `physunits.sty` into the new directory.
1. Figure out where your LaTeX local package documentation is installed.
1. Create a directory named `physunits` in that location.
1. Copy `physunits.pdf` into the new directory.
1. Run `texhash` or the equivalent to let LaTeX know the package is there.

# Uninstallation

## Linux (and Mac)
1. `sudo make localuninstall`

## Windows or if the above doesn't work for Linux/Mac
1. Figure out where your LaTeX local packages are installed.
1. Delete the directory named `physunits` in that location.
1. Figure out where your LaTeX local package documentation is installed.
1. Delete the directory named `physunits` in that location.
1. Run `texhash` or the equivalent to let LaTeX know the package is gone.
