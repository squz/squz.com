# squz.com is a static GitHub Pages site: there is nothing to build, so the
# only gate is that what the pages reference is actually servable.

.PHONY: check
check:
	./scripts/check-site.sh
