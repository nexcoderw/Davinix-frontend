# AI Studio system

The AI Studio is a creator-only, owner-scoped workflow from private project to moderated catalog submission. `CreatorProject` owns its script, revisions, characters, ordered scenes, private media references, generation jobs, exports, and publication submissions. Creator APIs always resolve resources through the authenticated owner; moderator decisions use a separate role-gated endpoint.

Script saves create an immutable snapshot before replacing current content. AI work uses a provider adapter and durable job state. Requests require explicit confirmation and an owner-scoped idempotency key. Concurrent and per-project quotas are enforced before enqueueing work. Provider output retains provenance and mock output is labeled.

Cost-bearing generation is disabled by default because the credit reservation/refund workflow does not exist yet. The mock adapter is for deterministic development only and creates no media. With no approved provider, the API returns an honest unavailable response. Provider secrets belong in environment configuration and must never be returned to clients.

Media records store private object keys, never file blobs, and serializers do not expose those keys. Upload authorization, signed preview delivery, malware scanning, retention, FFmpeg assembly, and production object storage remain release gates. Until verified export infrastructure exists, the export task records a failure instead of fabricating a completed movie.

Publication requires a completed export, rights declaration, AI disclosure, content warnings, and age rating. Submission creates a private catalog movie in review status. It never publishes automatically: only moderators or administrators may record a review decision, and publication remains a separate controlled operation.
