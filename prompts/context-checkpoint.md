Context checkpoint.

Before producing any patch, classify the current working context as GREEN, YELLOW, or RED.

Evaluate:
- Do you have the current versions of all files you would edit?
- Do you have the relevant tests?
- Do you have the latest git diff or patch state?
- Are there stale assumptions from earlier messages?
- Are logs or patches from previous iterations now obsolete?

Then say either:
A) safe to patch,
B) need these exact files/logs first,
C) reset recommended.
