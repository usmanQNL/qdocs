# qdocs

Public documentation, one folder per product. Each folder is its own MkDocs project.

| Product | Folder | Site |
| --- | --- | --- |
| QuellDAP | `quelldap/` | https://usmanqnl.github.io/qdocs/quelldap/ |

Preview one: `cd quelldap`, `pip install -r requirements.txt`, `mkdocs serve`.

To add a product: add a folder with its own `mkdocs.yml` and `requirements.txt`, and a link in `index.html`.
`bash build.sh` builds every folder.
