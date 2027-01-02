---
name: deploy-to-staging
description: Deploy current branch to staging. Use when the user says "deploy to staging", "push to staging", or wants to test their branch on the staging environment.
---
To deploy the current topic branch to staging:

```
git co staging && git pull && git merge - --no-edit && git push origin staging && git co -
```

In case of conflicts, the command will fail and you will need to resolve the conflicts manually.

The push triggers the staging deploy automatically; the sites are at `<site>.gobify.net`.
