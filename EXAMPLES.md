# Rendered views

These are the exact bytes `Render()` returns, captured from `gno test . -run TestDumpViews`.
Nothing here was hand-written. If the code changes, these change.

---

## `/r/redline`

````markdown
# Release checklist

**Current revision 1** · Created by `ari` · 2025-12-12 13:40 UTC

```text
run tests
keep logs 7 days
publish sums
```

## Latest proposal by state

| Proposal | Base rev | Approvals | Required | State |
|:---------|---------:|----------:|---------:|:------|
| [10](/r/redline/proposal/10) | 1 | 1 | 2 | Rejected |
| [1](/r/redline/proposal/1) | 1 | 1 | 2 | Open |

## Actions

- Read [revision history](/r/redline/history).
- Any account can submit a replacement for revision 1 with `Propose`.
- Maintainers can record one approval per open proposal with `Approve`.
- A maintainer can call `Merge` on an open proposal based on the current revision with at least 2 of 3 approvals.

Writes require a signed transaction.
````

---

## `/r/redline/proposal/1`

````markdown
# Release checklist / Proposal 1

**Open** · Proposed by `mina` · 2025-12-12 14:00 UTC

[Back to Release checklist](/r/redline) · Base revision 1 · Current revision 1

## Proposed change against revision 1

```diff
--- revision
+++ proposal
@@ 3 lines to 3 lines @@
 run tests
-keep logs 7 days
+keep logs 30 days
 publish sums
```

## Approvals

| Maintainer | Vote | Recorded (UTC) |
|:-----------|:-----|:---------------|
| `ari` | Approved | 2025-12-12 14:01 |
| `mina` | Pending | - |
| `sol` | Pending | - |

**Merge blocked** · 1 approval recorded · 2 of 3 required

1 more approval is needed from `mina` or `sol`. A maintainer can then submit `Merge` if revision 1 is still current.

[Revision history](/r/redline/history)
````

---

## `/r/redline/proposal/10` (rejected)

````markdown
# Release checklist / Proposal 10

**Rejected** · 2025-12-12 14:40 UTC

Proposed by `sol` · 2025-12-12 14:02 UTC

[Back to Release checklist](/r/redline) · Base revision 1 · Current revision 1

## Rejection reason

**Base revision superseded** · `BASE_SUPERSEDED`

[Proposal 11](/r/redline/proposal/11) merged as revision 3. Proposal 10 required revision 1 to remain current.

| State at closure | Actual | Required |
|:-----------------------|-------:|---------:|
| Current revision | 3 | 1 |
| Approvals | 1 | 2 |

## Proposed change against revision 1

```diff
--- revision
+++ proposal
@@ 3 lines to 3 lines @@
 run tests
-keep logs 7 days
+keep logs 14 days
 publish sums
```

## Votes at closure

| Maintainer | Vote | Recorded (UTC) |
|:-----------|:-----|:---------------|
| `ari` | Approved | 2025-12-12 14:03 |
| `mina` | No vote | - |
| `sol` | No vote | - |

Proposal 10 is closed. To request this change again, review the [current document](/r/redline) and submit a new `Propose` transaction.

[Revision history](/r/redline/history)
````

---

## `/r/redline/history`

````markdown
# Release checklist / Revision history

[Back to Release checklist](/r/redline) · **Current revision 3**

| Revision | Applied (UTC) | Action | Applied by | Proposal | Proposed by |
|---------:|:--------------|:-------|:-----------|---------:|:------------|
| 3 | 2025-12-12 14:40 | Merge | `ari` | [11](/r/redline/proposal/11) | `mina` |
| 2 | 2025-12-12 14:20 | Merge | `sol` | [3](/r/redline/proposal/3) | `ari` |
| 1 | 2025-12-12 13:40 | Create | `ari` | - | - |

[Document and proposals](/r/redline)
````
