.PHONY: test install

test:
	bash -n bin/chatgpt-agent
	bash -n bin/agent-compress
	bash -n bin/agent-reset-context
	bash -n bin/agent-scout
	bash -n bin/agent-pipeline
	bin/chatgpt-agent version
	tests/prompt-output-smoke.sh

install:
	./install.sh
