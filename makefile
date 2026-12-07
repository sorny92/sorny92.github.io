SRC = Esteve_Soria_Resume.md
OUT = Esteve_Soria_Resume.pdf

cv: $(OUT)

$(OUT): $(SRC) | check-tools
	pandoc $(SRC) --output $(OUT) --pdf-engine=xelatex

# Installs pandoc and everything the resume build needs:
#   - XeLaTeX engine with a working format file (xelatex.fmt)
#   - LaTeX packages used by the template and header-includes:
#     unicode-math, fontspec, xcolor, titlesec, geometry, amsmath
#   - Latin Modern OpenType fonts (the default font of the modern XeTeX kernel)
# Auto-detects the package manager; can also be run manually: make install
install:
	@if command -v apt-get >/dev/null 2>&1; then \
		sudo apt-get update && sudo apt-get install -y pandoc texlive-xetex texlive-latex-base texlive-latex-recommended texlive-latex-extra fonts-lmodern; \
	elif command -v dnf >/dev/null 2>&1; then \
		sudo dnf install -y pandoc texlive-xetex texlive-collection-latexrecommended texlive-titlesec; \
	elif command -v pacman >/dev/null 2>&1; then \
		if pacman -Si texlive-latexrecommended >/dev/null 2>&1; then \
			texlive_pkgs="texlive-xetex texlive-latexrecommended texlive-latexextra texlive-fontsrecommended"; \
		else \
			texlive_pkgs="texlive-core"; \
		fi; \
		if pacman -Si pandoc-cli >/dev/null 2>&1; then \
			sudo pacman -S --needed pandoc-cli $$texlive_pkgs; \
		else \
			sudo pacman -S --needed pandoc $$texlive_pkgs; \
		fi; \
	elif command -v zypper >/dev/null 2>&1; then \
		sudo zypper install -y pandoc texlive-xetex; \
	elif command -v brew >/dev/null 2>&1; then \
		brew install pandoc; \
		echo "Note: xelatex needs a LaTeX distribution, e.g.: brew install --cask mactex-no-gui"; \
	else \
		echo "ERROR: no supported package manager found (apt-get/dnf/pacman/zypper/brew)."; \
		echo "Install pandoc manually: https://pandoc.org/installing.html"; \
		exit 1; \
	fi

# Runs before every build; installs whatever is missing. Checks the real
# requirements: pandoc, a xelatex that can load its format file (tested by
# compiling a trivial document), and the LaTeX packages/fonts the template
# uses. kpsewhich cannot see *.fmt files, so the engine itself is the check.
check-tools:
	@tmp=$$(mktemp -d); printf '\\stop\n' > "$$tmp/fmtcheck.tex"; \
	command -v pandoc >/dev/null 2>&1 \
	  && xelatex -interaction=nonstopmode -output-directory="$$tmp" -jobname=fmtcheck "$$tmp/fmtcheck.tex" >/dev/null 2>&1 \
	  && kpsewhich fontspec.sty unicode-math.sty xcolor.sty titlesec.sty geometry.sty amsmath.sty lmroman10-regular.otf >/dev/null 2>&1; \
	rc=$$?; rm -rf "$$tmp"; \
	if [ $$rc -ne 0 ]; then echo "Missing build tools; installing..."; $(MAKE) install; fi

clean:
	rm -f $(OUT)

.PHONY: cv clean install check-tools