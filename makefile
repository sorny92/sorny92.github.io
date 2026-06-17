SRC = Esteve_Soria_Resume.md
OUT = Esteve_Soria_Resume.pdf

cv: $(OUT)

$(OUT): $(SRC)
	pandoc $(SRC) --output $(OUT) --pdf-engine=xelatex

clean:
	rm -f $(OUT)

.PHONY: cv clean