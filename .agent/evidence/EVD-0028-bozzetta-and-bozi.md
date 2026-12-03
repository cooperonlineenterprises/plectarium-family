---
{
  "schema_version": "harness.evidence.v1",
  "id": "EVD-0028",
  "title": "Verify the Bozzetta and Bozi family discovery wording",
  "task": "TASK-0019",
  "recorded_at": "2026-12-02",
  "result": "local_scope_verified",
  "subject_revision_or_fingerprint": "Family baseline 10c39767c15c9b952d25f4008c1dac7556a7f647 plus the discovery sources listed below."
}
---

The family checkout began clean. On December 2, 2026 at 22:09 UTC a local preview of the proposed sources passed checks of the names and roles in the README and identity note, every relative Markdown link in those files and DEC-0013, the existing owner repository coordinate and the family admission and suite support gates. Git reported a clean packet, historical import tree and November 25 decision, task and evidence.

| Discovery source | SHA-256 |
| --- | --- |
| `BOZZETTA_IDENTITY.md` | `89c870db776e6599de55b2b0e9640235604071601d7ed55762bd0ce0418babda` |
| `README.md` | `4fc230c65e77ddfd52de3cda90212c32e319871f417619c98d320d4ef43f1dc0` |
| `.agent/decisions/DEC-0013-bozzetta-and-bozi.md` | `0a6db6cc4480241cf772ea88917441f3ec5d0e278ac6d99c03cd98c856bb1d42` |

The read-only packet validator passed with zero errors and warnings using Python 3.14.0. After the designated refresh, the preview passed the harness check and all 15 existing tests under Python 3.13.9. This evidence covers local family discovery. Project identity and portrait belong to the standalone capability owner. External links were checked as recorded coordinates only.
