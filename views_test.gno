package redline

import (
	"testing"

	"chain/runtime"
)

// TestDumpViews writes the four views to disk so a human can read them.
func TestDumpViews(t *testing.T) {
	reset()

	a := address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
	b := address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb")
	c := address("g1cccccccccccccccccccccccccccccccccccccc")
	_ = runtime.ChainHeight

	doc.Title = "Release checklist"
	doc.Maintainers = []Maintainer{
		{Addr: a, Alias: "ari"},
		{Addr: b, Alias: "mina"},
		{Addr: c, Alias: "sol"},
	}
	doc.Threshold = 2
	doc.Revisions = []Revision{{
		Number: 1, Body: "run tests\nkeep logs 7 days\npublish sums",
		Applied: 1765546800, By: a, ByAlias: "ari", Action: "Create",
	}}
	doc.Proposals = []Proposal{{
		ID: 1, BaseRev: 1,
		Body:    "run tests\nkeep logs 30 days\npublish sums",
		Author:  b, AuthorAlias: "mina", Created: 1765548000, State: StateOpen,
		Votes: []Vote{{Voter: a, Alias: "ari", At: 1765548100}},
	}}
	doc.Proposals = append(doc.Proposals, Proposal{
		ID: 10, BaseRev: 1, Body: "run tests\nkeep logs 14 days\npublish sums",
		Author: c, AuthorAlias: "sol", Created: 1765548150, State: StateRejected,
		Votes: []Vote{{Voter: a, Alias: "ari", At: 1765548200}},
		ClosedAt: 1765550400, Reason: ReasonBaseSuperseded,
		ClosedRev: 3, ClosedFrom: 11, ClosedFromRev: 3,
	})
	doc.NextPropID = 12

	t.Log("=====BEGIN VIEW=HOME")
	t.Log(Render(""))
	t.Log("=====BEGIN VIEW=PROPOSAL")
	t.Log(Render("/proposal/1"))
	t.Log("=====BEGIN VIEW=REJECTED")
	t.Log(Render("/proposal/10"))

	// history needs a second revision
	doc.Revisions = append(doc.Revisions, Revision{
		Number: 2, Body: "run tests\nkeep logs 7 days\npublish sums\nsign release",
		Applied: 1765549200, By: c, ByAlias: "sol", Action: "Merge",
		FromProposal: 3, ProposedBy: a, ProposedAlias: "ari",
	})
	doc.Revisions = append(doc.Revisions, Revision{
		Number: 3, Body: "run tests\nkeep logs 30 days\npublish sums\nsign release",
		Applied: 1765550400, By: a, ByAlias: "ari", Action: "Merge",
		FromProposal: 11, ProposedBy: b, ProposedAlias: "mina",
	})
	t.Log("=====BEGIN VIEW=HISTORY")
	t.Log(Render("/history"))
	t.Log("=====END VIEWS")
}
