.PHONY: serve build draw demos lint clean

# A preview at http://localhost:1313 that follows your edits
serve: output
	hugo server

build: output
	hugo --minify --gc --cleanDestinationDir --panicOnWarning

# The graphs and recordings that main published last. `make clean` forgets them.
output:
	git fetch --quiet --depth 1 origin output
	mkdir output
	git archive FETCH_HEAD | tar -x -C output

# Or make them here: every graph, and the demos that changed
draw:
	graph/draw.sh
demos:
	demos/record.sh

lint:
	shellcheck graph/draw.sh demos/record.sh
	shfmt -d -i 4 graph/draw.sh demos/record.sh

clean:
	rm -rf public resources output
