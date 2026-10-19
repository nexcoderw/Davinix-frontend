# Administration system

Phase 8 adds a Django-authoritative administrative API and responsive Flutter Web console. Access is denied by default. Platform administrators and superusers have full access; moderators are limited to moderation; Django groups provide Content Administrator, Creator Support, Finance Administrator, Analytics Viewer, and Super Administrator capabilities.

Administrative mutations require explicit reasons and create immutable audit events. The vertical slice covers account restriction/restoration, creator verification, publication review, moderation decisions, payout approval/rejection, validated settings, aggregates, and verified database health. Existing catalog, Studio, community, and billing records are reused.

The UI currently exposes overview, moderation, audit, and system-health screens. Remaining specialized tables use the API or Django Admin until dedicated Flutter views are completed.
