# crudProject

See the details for CrudProject from here: http://www.cs.ubbcluj.ro/~dan/ma/labPlan.html

In this repository, you should maintain your work for the CrudProject project for both projects (Native and Non-Native).
Eg. You should have a directory structure like this:

- idea - maintaining a Readme.md file with the project idea.
- native - for the native project.
- non-native - for non-native project.

## Short description

This app lets you capture and organize your thoughts. Add the title and text, pick how you felt (mood), label the topic, and set how strong it felt. Your data is saved on your device and syncs to the server when online. You can view, edit, or delete thoughts anytime. It works smoothly even when you’re offline.

## Domain details (Entity: Thought)

- **id**: unique identifier for each thought (auto-generated)
- **timestamp**: when the thought was logged (auto-generated)
- **title**: a short title for the thought
- **content**: the text of your thought
- **mood**: your emotional state when logging the thought (e.g., happy, anxious, neutral)
- **topic**: a short label or category for the thought (e.g., work, personal, idea)
- **intensity**: how strong or impactful the thought felt (e.g., scale 1–5)

## CRUD operations

- **Create**: Add a new thought by entering title, content, mood and topic, choosing intensity (1–5); timestamp is set automatically. Required fields are validated before saving.
- **Read**: View a list of thoughts and open a detail view to see full content (title, mood, topic, intensity).
- **Update**: Modify any field of an existing thought (e.g., correct the title, content, change mood, topic, adjust intensity).
- **Delete**: Remove a thought from your list. A brief confirmation step prevents accidental deletions.

## Persistence details

- **Local DB (offline-first)**:
  - Create: New thoughts are immediately stored locally for instant availability and synced with the server later on.
  - Read: Lists and details load from the local database for fast, reliable access.
  - Update: Edits are written locally and queued for sync if offline.
  - Delete: Deletions are marked locally and queued for removal on the server.
- **Server (sync when online)**:
  - Create: New thoughts are pushed to the server.
  - Update: Local edits are synchronized to keep the server version current.
  - Delete: Deletions are propagated to remove the server copy.
  - Read: Periodic refresh fetches the latest server data to reconcile and update the local DB.

## Offline behavior

- **Create (offline)**: The thought is saved locally and added to a sync queue. When the device goes online, it is uploaded to the server and assigned/confirmed with a server id.
- **Read (offline)**: The list and detail screens read entirely from the local database. Any server refresh is deferred until connectivity returns.
- **Update (offline)**: Changes are persisted locally and flagged as "pending update." On reconnection, the pending update is sent to the server and the local record is refreshed.
- **Delete (offline)**: The thought is soft-deleted or flagged as "pending delete" locally, so it disappears from the list. On reconnection, the delete request is sent to the server.

## App mockups

<img src="mockups.png" alt="mockups">
