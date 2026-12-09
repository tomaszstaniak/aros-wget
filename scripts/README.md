# Workflow scripts

| Script | Use |
|---|---|
| `env.sh` | sourced by the others: finds the repository and reads `local.env` |
| `bootstrap.sh [id]` | fetch the pinned source, create `work/<id>`, apply the patch series |
| `build.sh v1\|abiv11\|raspi [configure\|make]` | configure and build `work/wget` for one ABI |
| `save-patches.sh <id>` | export the commits of `work/<id>` as `patches/<id>/` and `series` |

`../local.env.example` documents the settings; copy it to the ignored `../local.env`.
Values already set in the environment win over the file; values starting with `./` or
`../` resolve from the directory of `local.env`. The scripts need bash.

Commands and requirements: [development](../docs/development.md).
