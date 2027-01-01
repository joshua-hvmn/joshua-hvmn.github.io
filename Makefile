.PHONY: serve build lint clean

# A preview at http://localhost:1313 that follows your edits
serve: data/releases.json
	hugo server

build: data/releases.json
	hugo --minify --gc --cleanDestinationDir --panicOnWarning

# Delete it, or run `make clean`, to fetch the releases again
data/releases.json: bin/releases.sh $(wildcard content/projects/*/)
	bin/releases.sh

lint:
	shellcheck bin/releases.sh
	shfmt -d -i 4 bin/releases.sh

clean:
	rm -rf public resources data/releases.json
