# AI Usage Notes

AI was used as an acceleration partner for:

- Translating the assessment into a scoped product surface for an HR manager.
- Drafting the Rails model/API/UI structure.
- Identifying performance-sensitive seed design with deterministic bulk upserts.
- Producing initial test coverage ideas for model validation, insight calculations, and API workflow.

Human review and engineering judgment were applied to:

- Keep salary values as integer cents.
- Preserve PostgreSQL as the relational database choice.
- Add indexes based on the required insight queries.
- Keep the React UI inside Rails importmaps to reduce setup friction.
- Document trade-offs explicitly for reviewers.

Prompts were intentionally task-focused:

```text
Build a Rails/PostgreSQL salary management app for an HR manager with CRUD employees, country salary insights, React UI, deterministic 10k seed data, and fast tests.
```

```text
Review the domain model for salary management. Prefer simple production-ready choices, indexed aggregate queries, and auditable salary changes.
```
