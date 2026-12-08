# Simple commands for the IG. Tool versions: scripts/versions.env.
.PHONY: dev build build-offline sushi validate-examples qa clean install

install:
	npm ci

sushi:
	npx --no-install sushi build .

build:
	scripts/_genonce.sh
	scripts/check-qa.sh

# Without the terminology server: faster, works offline, checks less.
build-offline:
	scripts/_genonce.sh -tx n/a
	scripts/check-qa.sh

# Watch mode: rebuilds on every save and serves the site (DEV_PORT, default 8090).
dev:
	scripts/dev.sh

validate-examples: sushi
	scripts/validate-examples.sh

qa:
	scripts/check-qa.sh

clean:
	rm -rf output temp template fsh-generated
