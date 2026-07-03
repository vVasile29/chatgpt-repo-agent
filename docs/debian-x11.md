# Debian 13 X11 Notes

Install dependencies:

```bash
sudo apt update
sudo apt install git bash python3 rsync zip xclip xdg-utils
```

`chatgpt-agent handoff` uses:

```text
xclip     copy zip path to clipboard
xdg-open  open the containing folder
```

The browser may not accept file-object paste reliably on X11. The recommended flow is:

```bash
chatgpt-agent pack --compress main src tests
```

Then drag the selected zip from your file manager into the ChatGPT window.

The path is also copied to clipboard, so you can paste it into a file picker if your desktop environment supports that.


## Disable clipboard integration

On X11, clipboard tools such as `xclip` keep a small helper process alive to own the clipboard selection. `chatgpt-agent` backgrounds that helper, but you can disable clipboard handling completely when generating prompts:

```bash
CHATGPT_AGENT_NO_CLIPBOARD=1 chatgpt-agent prompt --scout "Update the README."
```

The prompt will still be written to `.agent/prompt.txt`; paste it manually with:

```bash
cat .agent/prompt.txt
```
