---- MODULE Contract ----
\* sync: 666420b9c7d9f8c5ee4d37fdc067bbdbe4ba3d73
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:6@666420b
\* anchor accepted: verification/model.k:6@666420b
\* anchor post: verification/model.k:6@666420b
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {4,8}
Observed == {4,8}
PostOK == {1,2,3,4,5,6,7,8,9,10}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:6@666420b
Evaluate == /\ sample = 0
            /\ \E i \in 1..Cases :
                /\ sample' = i
                /\ accepted' = (i \in Observed)
                /\ post' = (i \in PostOK)
\* anchor Done: model-only — terminal observation
Done == /\ sample > 0
        /\ UNCHANGED vars
Next == Evaluate \/ Done
ContractHolds == (sample = 0) \/ ((accepted = (sample \in Expected)) /\ post)
====
