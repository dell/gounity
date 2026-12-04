.PHONY: all
all: go-build

ifneq (on,$(GO111MODULE))
export GO111MODULE := on
endif

#.PHONY: go-dep
go-dep:
	go mod download && go mod verify

.PHONY: go-build
go-build:
	git config core.hooksPath hooks
	go build .

#
# Tests-related tasks
#
.PHONY: go-unittest
go-unittest: go-build
	go test -json ./... -run ^Test

.PHONY: go-coverage
go-coverage: go-build
	go test -json -covermode=atomic -coverpkg=./... -coverprofile gounity_coverprofile.out ./... -run ^Test

.PHONY: unit-test
unit-test:
	@bash -c 'eval "$$(cd ../.. && tools/get-project-ci-params.sh gounity)"; GITHUB_OUTPUT=/dev/null ../../.github/actions/go-code-tester/entrypoint.sh "$$CODE_COVERAGE_TARGET" "." "$$SKIP_LIST" "true" "$$SKIP_TEST" "$$RUN_TEST" "$$EXCLUDE_DIRECTORIES"'