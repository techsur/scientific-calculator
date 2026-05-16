# Graphviz

Graphviz renders DOT graph files produced by Dependency Cruiser or other graph tools.

## Verify

```powershell
dot -V
npm run graphviz:version
```

## Dependency Cruiser Graph

```powershell
npm run deps:dot
npm run deps:svg
```

This creates:

- `graph.dot`
- `graph.svg`

`graph.dot` is ignored by git. Commit rendered graph artifacts only when intentionally capturing a review snapshot.
