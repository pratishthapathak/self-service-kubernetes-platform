# Backstage integration

`template.yaml` is a Backstage Scaffolder template. Register it in a Backstage
instance that has GitHub integration and the standard Scaffolder actions enabled.
The included skeleton creates a GitHub repository and registers its catalog
entry.

This project does not ship a Backstage server or credentials. Do not put a
GitHub token in the repository. The generated repository can be deployed to the
local demo cluster by running `scripts/up.ps1` from this project and supplying
the generated repository URL.
