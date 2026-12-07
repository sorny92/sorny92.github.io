SRC = Esteve_Soria_Resume.md
STYLE = resume-style.typ
OUT = Esteve_Soria_Resume.pdf
BUILD = build

cv: $(OUT)

# Markdown -> Typst (via pandoc) -> PDF (via typst). No TeX Live needed.
$(OUT): $(SRC) $(STYLE) | check-tools
	mkdir -p $(BUILD)
	pandoc $(SRC) -o $(BUILD)/body.typ
	{ cat $(STYLE); printf '\n'; cat $(BUILD)/body.typ; } > $(BUILD)/resume.typ
	typst compile $(BUILD)/resume.typ $(OUT)

# Just checks the two tools exist; prints a hint if something is missing.
check-tools:
	@command -v pandoc >/dev/null 2>&1 || { echo "Missing pandoc: https://pandoc.org/installing.html"; exit 1; }
	@command -v typst >/dev/null 2>&1 || { echo "Missing typst: download a binary from https://github.com/typst/typst/releases (or: pacman -S typst / brew install typst)"; exit 1; }

clean:
	rm -f $(OUT)
	rm -rf $(BUILD)

.PHONY: cv clean check-tools