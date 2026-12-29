# fjord.daemonless.io

ZENSICAL = zensical
FJORD_SRC ?= ../fjord
# Zensical opens many files via pygments; raise the fd limit where allowed.
ZEN_ULIMIT = ulimit -n $$(ulimit -Hn) 2>/dev/null || true;

.PHONY: build build-demo smoke-demo serve clean

build:
	@echo "==> Building site with Zensical..."
	$(ZEN_ULIMIT) $(ZENSICAL) build -f zensical.toml
	@python3 scripts/check-rendered.py site

build-demo:
	@echo "==> Building interactive demo into site/demo/..."
	FJORD_SRC="$(FJORD_SRC)" sh scripts/build-demo.sh site
	@python3 scripts/check-rendered.py site

smoke-demo:
	@echo "==> Smoke-testing site/demo/ in headless Chrome..."
	node "$(FJORD_SRC)/ui/scripts/smoke-demo.mjs" site/demo

serve: build
	@echo "==> Serving site/ at http://0.0.0.0:8002"
	python3 -m http.server -d site --bind 0.0.0.0 8002

clean:
	rm -rf site/
