package redline

import (
	"strings"
	"testing"

	"chain/runtime"
)

func reset() {
	doc = Document{Title: DefaultTitle, Threshold: 2, NextPropID: 1}
}

// TestLifecycle walks the full path: create, propose, approve, block, merge,
// reject. Every assertion reads the rendered Markdown, so the test proves what
// the reader would see.
func TestLifecycle(t *testing.T) {
	reset()

	a := address("g1aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa")
	b := address("g1bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb")
	c := address("g1cccccccccccccccccccccccccccccccccccccc")

	// Seed directly; realm calls need a live realm context we do not have here.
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
	_ = runtime.ChainHeight // touch the import so it stays honest about the env

	home := Render("")
	if !strings.Contains(home, "Current revision 1") {
		t.Fatalf("home missing revision line:\n%s", home)
	}

	// Proposal 1 against revision 1, no votes yet.
	doc.Proposals = []Proposal{{
		ID: 1, BaseRev: 1,
		Body:    "run tests\nkeep logs 30 days\npublish sums",
		Author:  b, AuthorAlias: "mina", Created: 1765548000, State: StateOpen,
	}}
	doc.NextPropID = 2

	pp := Render("/proposal/1")
	if !strings.Contains(pp, "**Open**") {
		t.Fatalf("proposal should be open:\n%s", pp)
	}
	if !strings.Contains(pp, "Merge blocked") {
		t.Fatalf("proposal with zero votes should be blocked:\n%s", pp)
	}
	if !strings.Contains(pp, "-keep logs 7 days") || !strings.Contains(pp, "+keep logs 30 days") {
		t.Fatalf("diff lines missing:\n%s", pp)
	}

	// One approval: still blocked, shortfall 1.
	doc.Proposals[0].Votes = []Vote{{Voter: a, Alias: "ari", At: 1765548100}}
	pp = Render("/proposal/1")
	if !strings.Contains(pp, "1 more approval is needed") {
		t.Fatalf("expected shortfall of one:\n%s", pp)
	}

	// Two approvals: ready.
	doc.Proposals[0].Votes = append(doc.Proposals[0].Votes,
		Vote{Voter: c, Alias: "sol", At: 1765548200})
	pp = Render("/proposal/1")
	if !strings.Contains(pp, "**Ready to merge**") {
		t.Fatalf("expected ready to merge:\n%s", pp)
	}

	// A competing proposal also based on revision 1 gets superseded once
	// proposal 1 lands as revision 2.
	doc.Proposals = append(doc.Proposals, Proposal{
		ID: 2, BaseRev: 1, Body: "run tests\nkeep logs 14 days\npublish sums",
		Author: c, AuthorAlias: "sol", Created: 1765548300, State: StateOpen,
	})
	doc.NextPropID = 3

	// Simulate merge the way Merge() would leave state.
	head, _ := headRevision()
	_ = head
	doc.Revisions = append(doc.Revisions, Revision{
		Number: 2, Body: doc.Proposals[0].Body, Applied: 1765548400,
		By: a, ByAlias: "ari", Action: "Merge",
		FromProposal: 1, ProposedBy: b, ProposedAlias: "mina",
	})
	doc.Proposals[0].State = StateMerged
	doc.Proposals[0].ClosedAt = 1765548400
	doc.Proposals[0].ClosedRev = 2

	newHead, _ := headRevision()
	dd := decide(doc.Proposals[1], newHead)
	if dd.Verdict != VerdictRejected || dd.Code != ReasonBaseSuperseded {
		t.Fatalf("proposal 2 should be rejected as superseded, got %+v", dd)
	}
	doc.Proposals[1].State = StateRejected
	doc.Proposals[1].Reason = dd.Code
	doc.Proposals[1].ClosedAt = 1765548400
	doc.Proposals[1].ClosedRev = 2
	doc.Proposals[1].ClosedFrom = 1
	doc.Proposals[1].ClosedFromRev = 2

	rej := Render("/proposal/2")
	if !strings.Contains(rej, "**Rejected**") {
		t.Fatalf("proposal 2 should render as rejected:\n%s", rej)
	}
	if !strings.Contains(rej, ReasonBaseSuperseded) {
		t.Fatalf("rejection code missing:\n%s", rej)
	}

	hist := Render("/history")
	if !strings.Contains(hist, "| 2 |") || !strings.Contains(hist, "| 1 |") {
		t.Fatalf("history should list both revisions:\n%s", hist)
	}

	bad := Render("/proposal/abc")
	if !strings.Contains(bad, "Malformed proposal id") {
		t.Fatalf("bad path should be explained:\n%s", bad)
	}

	t.Logf("home=%d proposal=%d rejected=%d history=%d",
		len(home), len(pp), len(rej), len(hist))
}
