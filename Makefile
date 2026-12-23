.PHONY: help lint test prepare image

help:
	@echo "make lint      Check Bash and GitHub Actions"
	@echo "make test      Test profiles offline"
	@echo "make prepare   Fetch pinned inputs and assemble the pi-gen tree"
	@echo "make image     Build the Lite image on Linux x86_64 with Docker"

lint:
	shellcheck scripts/*.sh tests/*.sh stage/90-digipi/*.sh
	actionlint

test:
	bash tests/profiles.sh

prepare: test
	bash scripts/build.sh prepare

image: test
	bash scripts/build.sh image
