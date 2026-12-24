---
name: verify
description: Check a change to this site before calling it done. Use after editing index.html, 404.html, the scripts or the workflows.
---

# Verify a change

1. Run `bash scripts/check.sh` and fix what fails.
2. If an external link changed, run `./scripts/check-links.sh`. If the network blocks a site, say
   which one instead of calling the link dead.
3. If the page changed, look at it. The checks don't see layout.
   - Serve it: `python3 -m http.server 8000 --bind 127.0.0.1`, then stop the server when done.
   - Open it at 1280 px and at 375 px wide. The layout changes at 720 px.
   - Look at the section you changed, the sticky nav, and that nothing scrolls sideways.
   - With no browser, say the layout wasn't checked.
4. Read the text diff. List every changed fact (employer, title, date, number, skill) and where
   it came from. Anything I didn't supply comes out.
5. Say what you couldn't check.
