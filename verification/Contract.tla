---- MODULE Contract ----
\* sync: 80ff8ca709dd5de9e7ba3cb91863aae9e4a2508e
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@80ff8ca
\* anchor accepted: verification/model.k:5@80ff8ca
\* anchor post: verification/model.k:5@80ff8ca
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {10,12,14,17,28,30,32,35,37}
Observed == {10,12,14,17,28,30,32,35,37}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@80ff8ca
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
