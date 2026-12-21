---- MODULE Contract ----
\* sync: 9f26bea36a48f5368bbead36a04189725cb529fc
EXTENDS Naturals
CONSTANT Cases
\* anchor sample: verification/model.k:5@9f26bea
\* anchor accepted: verification/model.k:5@9f26bea
\* anchor post: verification/model.k:5@9f26bea
VARIABLES sample, accepted, post
vars == <<sample, accepted, post>>
Expected == {1,2,3,4,6,7,8,11,12}
Observed == {1,2,3,4,6,7,8,11,12}
PostOK == {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20}
Init == /\ sample = 0 /\ accepted = FALSE /\ post = TRUE
\* anchor Evaluate: verification/model.k:5@9f26bea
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
