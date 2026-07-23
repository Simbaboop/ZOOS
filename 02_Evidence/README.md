# Evidence Layer

This layer stores source-linked observations used by ZOOS decisions and calibration.

Every evidence record must have a stable ID, capture date, evidence class, source or
provenance, related opportunity IDs, and verification status. Confirmed, inferred,
and unknown information must remain distinct. Model-generated claims are not
confirmed evidence without independent verification.

Evidence records are append-only in meaning: corrections must retain the prior
claim and document who changed it, when, and why. Experience may add evidence and
outcomes automatically, but it may not modify `00_Canonical`.

Use the existing directories for sources, interviews, market observations,
experiments, and outcome records. Opportunity records should refer to evidence by
stable ID rather than duplicating an unsupported claim.
