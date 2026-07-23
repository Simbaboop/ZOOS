# Migration from Legacy Canon

No file named or identified as “ZOOS v3 Canonical Specification” existed at
implementation time. The map below applies to the closest existing canonical
material and records the intended v3 mapping supplied by the milestone directive.

| Existing or intended v3 section | New authoritative specification |
|---|---|
| Definition and Mission | Constitution |
| Operating Modes | Canonical Execution Specification |
| Engine Interfaces | Engine Specification |
| Dynamic Council | Dynamic Council Specification |
| Evidence and Negation | Evidence & Validation Specification |
| Knowledge Graph | Knowledge & State Specification |
| API and Agent Architecture | **PROVISIONAL RUNTIME REFERENCE**; none found or created |
| Governance Laws | Constitution |
| Legacy Run Templates / Run Call Registry | ZOOS Invocation Standard v1.0 |
| Canonical Output Format | Output Contracts |

Legacy mapping:

| Existing file | Treatment |
|---|---|
| `00_Canonical/ZOOS_Canonical_Specification.md` | Preserved; identity and execution concerns superseded where explicitly mapped |
| `00_Canonical/Decision_Protocol.md` | Preserved; basic decision audit fields retained and extended by Output Contracts |
| `00_Canonical/Definitions_and_Ontology.md` | Preserved; core opportunity/evidence definitions retained; lifecycle extended by Knowledge & State |
| `00_Canonical/Run_Call_Registry.md` | Preserved for migration; superseded by `05_Invocation/ZOOS_Invocation_Standard_v1.0.md` |
| `00_Canonical/Validation_Rules.md` | Preserved; extended by Evidence & Validation |
| Other `00_Canonical` files | Preserved and still applicable unless a versioned specification explicitly supersedes the same concern |

No runtime services, APIs, or agent architecture were created.

Historical call families may remain as internal execution examples. They are not
public selectors and do not override natural-language intent interpretation.
