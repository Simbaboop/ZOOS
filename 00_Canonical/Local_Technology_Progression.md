# Local Technology Progression

## Stage 1 â€” Files and version control

Use:

- Markdown for specifications and case studies;
- YAML or JSON for opportunity records;
- CSV for prediction, decision, and calibration logs;
- Git for history and auditability.

Exit criterion:

- repository structure active;
- first opportunity records logged;
- first completed calibration cycle;
- canonical and operational memory separated.

## Stage 2 â€” Searchable structured storage

Add:

- SQLite or PostgreSQL;
- full-text search;
- stable identifiers;
- normalized evidence, decisions, tests, and outcomes;
- metadata filters.

Exit criterion:

- cases can be queried by sector, vehicle, decision, status, failure type, and date.

## Stage 3 â€” Local semantic retrieval

Add:

- PostgreSQL with pgvector or equivalent;
- local or controlled embeddings;
- structured retrieval before semantic retrieval;
- source-linked retrieval;
- citations attached to generated conclusions.

Exit criterion:

- ZOOS can retrieve relevant prior cases without treating similarity as proof.

## Stage 4 â€” Evaluation harness

Add:

- benchmark cases;
- expected critical evidence;
- prohibited assumptions;
- acceptable decision ranges;
- regression tests;
- model comparisons.

Exit criterion:

- prompt or model changes can be tested for improvement or regression.

## Stage 5 â€” Model-assisted refinement

Allow models to:

- retrieve comparable cases;
- identify contradictions;
- flag scoring anomalies;
- estimate calibrated confidence;
- generate challenger reviews;
- propose amendments;
- compare reasoning with canon.

Constraint:

Models may recommend canonical changes but may not ratify or silently apply them.
