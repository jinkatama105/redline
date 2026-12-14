# Redline

An on-chain document that requires approval to change.

Redline is a [Gno.land](https://gno.land) realm. It stores one text document. Anyone
may propose a replacement. A fixed roster of maintainers votes. When the approval
threshold is reached and the base revision is still current, a maintainer merges the
proposal and the revision advances by one.

The reason it belongs on Gno rather than another chain: the realm renders its own
Markdown page, so the document, the diff, the vote count and the rule that decides
whether a merge is allowed all live in one place, readable by anyone, with no
frontend to drift out of sync.

## Why

A DAO constitution, a protocol spec or a set of community rules usually lives in two
worlds: the text on GitHub, the votes on-chain. Nothing guarantees the two agree.
Redline keeps them together. A reader sees the current text, the proposed text
side by side, who approved it, and what is still missing before it can land.

## Views

The realm serves four views from path segments.

| Path | Shows |
|:--|:--|
| `/r/redline` | Current revision, full text, proposal table, available actions |
| `/r/redline/proposal/<id>` | Diff against the base revision, approvals, what remains before merge |
| `/r/redline/history` | Every revision, newest first, with who merged and which proposal produced it |
| `/r/redline/proposal/<id>` (rejected) | The stored rejection, the merge that displaced it, actual vs required values |

## Rules

- The first caller of `Create` becomes maintainer `creator`.
- Maintainers add members with `AddMaintainer` and set the approval count with `SetThreshold`.
- `Propose` is open to any account. It stores an immutable replacement body against the current revision.
- `Approve` is maintainer-only, one vote per account per proposal, recorded with chain time.
- `Merge` requires maintainer role, an open proposal, a base revision equal to the current
  revision, and at least `threshold` approvals.
- When a merge advances the revision, every other open proposal is re-evaluated. Proposals
  whose base is no longer current are closed with `BASE_SUPERSEDED` and the evidence is saved.

## The single source of truth

`decide()` in `decision.gno` returns the verdict, the code, the approval count, the
shortfall and the names still pending. `Merge()` calls it with transaction state and
refuses anything that is not `ready`. The renderer calls the same function with the
same state. The page therefore cannot claim an outcome the code would refuse, and it
cannot hide one the code would allow.

## Rendering discipline

Markdown has no CSS and no script, so the page carries no decoration that has no
meaning. Concretely:

- No emoji used as icons. State is a word: `Open`, `Merged`, `Rejected`.
- Numbers right-aligned in tables.
- Links only for destinations. Write operations appear as inline code, never as links,
  so a clickable label can never suggest a state change.
- Document text is wrapped in a fence longer than any backtick run inside it, so document
  content cannot close the fence early and impersonate page chrome.
- Table cells escape pipes and newlines from stored values.
- A blocked proposal shows the shortfall and remaining names. `Rejected` is reserved for a
  stored closing decision, never inferred from a low vote count.

## Build

```
gno test .
```

Two tests run. `TestLifecycle` walks create, propose, one approval (blocked), two approvals
(ready), a competing proposal, merge, supersede, rejection, history and a malformed path.
`TestDumpViews` prints the four rendered views.

Gas for the full lifecycle walk: about 26,300,000.

## Files

| File | Contents |
|:--|:--|
| `state.gno` | Data types, `Create`, `SetTitle`, `AddMaintainer`, `SetThreshold`, `Propose`, `Approve`, `Merge`, helpers |
| `decision.gno` | `Decision` type and `decide()`, the single source of truth |
| `render.gno` | `Render()` and the four view builders |
| `diff.gno` | Bounded line diff, UTC time formatting |
| `redline_test.gno` | Lifecycle test |
| `views_test.gno` | Dumps the four views |

## Limits

The diff aligns lines by index rather than running an LCS. That is deliberate: an LCS
inside on-chain execution costs memory the VM should not spend on rendering. For short
documents the result is what a reviewer expects; for heavily rearranged text the diff
will show more changed lines than strictly necessary.

There is no pagination. Every proposal is listed. A document with thousands of proposals
would render a long page; the realm is sized for a document a group actually governs.
