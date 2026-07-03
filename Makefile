.PHONY: test install

test:
	bash -n bin/chatgpt-agent
	bash -n bin/agent-compress
	bash -n bin/agent-reset-context
	bash -n bin/agent-scout
	bin/chatgpt-agent version

install:
	./install.sh
