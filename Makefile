.PHONY: setup run test solve render check

setup:
	dart pub get

run:
	@echo "Serving Prismfall at http://localhost:8080 ..."
	python3 -m http.server 8080 --directory web

test:
	dart test

solve:
	dart run bin/prismfall.dart solve

render:
	dart run bin/prismfall.dart render assets/previews

check:
	dart analyze
	dart test
	dart run bin/prismfall.dart solve
