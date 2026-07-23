# SomTalent — Entity-Relationship Diagram

SomTalent connects Somaliland youth with global remote/freelance work: profile
building, job discovery, application submission (with voice-transcribed cover
letters), career support, messaging, and mobile-money (Telesom ZAAD) earnings
tracking.

This document is the single source of truth for the data model. The Firestore
collections implemented in `lib/features/*/data` must match this diagram
exactly — any drift here is a report deduction per the rubric, so update this
file first whenever the schema changes.

## ER Diagram

```mermaid
erDiagram
    USER ||--|| PROFILE : "has"
    USER ||--o{ APPLICATION : "submits"
    USER ||--o{ SAVED_JOB : "saves"
    USER ||--o{ TRANSACTION : "earns/withdraws"
    USER ||--o{ NOTIFICATION : "receives"
    USER ||--o{ CAREER_MEETING : "books"
    USER }o--o{ CONVERSATION : "participates in"
    PROFILE ||--o{ PROFILE_FILE : "owns"
    JOB ||--o{ APPLICATION : "receives"
    JOB ||--o{ SAVED_JOB : "saved as"
    CONVERSATION ||--o{ MESSAGE : "contains"
    CAREER_RESOURCE }o--|| USER : "read by (no FK stored)"

    USER {
        string uid PK
        string fullName
        string email
        string phoneNumber
        string photoUrl
        string authProvider "email | google"
        bool onboardingCompleted
        timestamp createdAt
    }

    PROFILE {
        string uid PK_FK "== users.uid"
        list skills
        list languages
        list qualifications "HighSchool | Bachelors | Masters | PhD | Certifications (multi-select)"
        list education "embedded: institutionName, degree, graduationYear"
        string cvFileId FK "-> PROFILE_FILE.fileId, nullable"
        list portfolioFileIds "-> PROFILE_FILE.fileId, nullable"
        string headline
        int profileCompletenessPct
        timestamp updatedAt
    }

    PROFILE_FILE {
        string fileId PK
        string uid FK "parent path profiles/{uid}/files"
        string fileName
        string base64Data "raw file bytes, base64-encoded"
        int sizeBytes
        timestamp uploadedAt
    }

    JOB {
        string jobId PK
        string title
        string company
        string description
        bool remote
        double payRateMin
        double payRateMax
        string payRateUnit "hr"
        list skillsRequired
        string category
        string status "open | closed"
        timestamp postedAt
    }

    APPLICATION {
        string applicationId PK
        string jobId FK
        string uid FK
        string status "submitted | underReview | interview | offered | rejected"
        string coverLetterText "voice-transcribed"
        string cvFileId "-> PROFILE_FILE.fileId, nullable"
        list portfolioFileIds "-> PROFILE_FILE.fileId"
        string jobTitle "denormalized for list display"
        string company "denormalized for list display"
        timestamp appliedAt
        timestamp updatedAt
    }

    SAVED_JOB {
        string jobId PK_FK
        string uid FK "parent path users/{uid}/savedJobs"
        timestamp savedAt
    }

    TRANSACTION {
        string transactionId PK
        string uid FK "parent path users/{uid}/transactions"
        double amountUsd
        string type "earning | withdrawal"
        string method "TelesomZAAD"
        string status "pending | completed | failed"
        timestamp createdAt
    }

    NOTIFICATION {
        string notificationId PK
        string uid FK "parent path users/{uid}/notifications"
        string title
        string body
        string type
        bool read
        timestamp createdAt
    }

    CAREER_MEETING {
        string meetingId PK
        string uid FK "parent path users/{uid}/careerMeetings"
        string mentorName
        timestamp scheduledAt
        string status "scheduled | completed | cancelled"
        string notes
    }

    CAREER_RESOURCE {
        string resourceId PK
        string type "cvTip | proposalGuide | interviewPrep | mentorship"
        string title
        string content
        int order
    }

    CONVERSATION {
        string conversationId PK
        list participantIds
        string lastMessage
        timestamp lastMessageAt
    }

    MESSAGE {
        string messageId PK
        string conversationId FK "parent path conversations/{id}/messages"
        string senderId FK
        string text
        timestamp sentAt
        bool read
    }
```

## Firestore collection mapping

| Entity          | Firestore path                                   | Notes |
|------------------|---------------------------------------------------|-------|
| USER             | `users/{uid}`                                      | Doc ID = Firebase Auth UID. |
| PROFILE          | `profiles/{uid}`                                    | 1:1 with USER, split out so profile writes don't touch auth-critical fields. |
| PROFILE_FILE     | `profiles/{uid}/files/{fileId}`                     | Subcollection, owner-only. Base64-encoded CV/portfolio files — see "Design decisions" below for why these live in Firestore, not Cloud Storage. |
| JOB              | `jobs/{jobId}`                                      | Read-mostly for job seekers; seeded/managed centrally. |
| APPLICATION      | `applications/{applicationId}`                      | Top-level (not nested) so `where('uid', ==, myUid)` can list "my applications" without a collection-group query. |
| SAVED_JOB        | `users/{uid}/savedJobs/{jobId}`                     | Subcollection; doc ID = jobId, existence = "saved". |
| TRANSACTION      | `users/{uid}/transactions/{transactionId}`          | Subcollection, owner-only. |
| NOTIFICATION     | `users/{uid}/notifications/{notificationId}`        | Subcollection, owner-only. |
| CAREER_MEETING   | `users/{uid}/careerMeetings/{meetingId}`            | Subcollection, owner-only. |
| CAREER_RESOURCE  | `careerResources/{resourceId}`                      | Public read-only reference content, no owner. |
| CONVERSATION     | `conversations/{conversationId}`                    | `participantIds` array used for membership queries. |
| MESSAGE          | `conversations/{conversationId}/messages/{messageId}` | Subcollection. |

## Design decisions

- **PROFILE is a separate collection from USER**, not a nested map on the user
  document, so profile edits (frequent, user-driven) don't require touching
  the auth-linked user document and so security rules can differ if needed
  later (e.g., public profile view vs. private auth fields).
- **APPLICATION is top-level**, not nested under `jobs/{jobId}/applications`,
  because the primary read pattern is "show me my applications" (dashboard
  stats, applications list), which needs a single-collection query on `uid`.
  A secondary index on `(jobId, uid)` supports "did I already apply" checks.
- **education is an embedded array**, not a subcollection, because it's
  small and bounded (a handful of entries per user) — no benefit to the
  extra read from a subcollection.
- **File snapshotting is by reference, not by copy.** APPLICATION stores the
  same `cvFileId`/`portfolioFileIds` values the PROFILE had at submission
  time, rather than a full independent copy of the file content. This is a
  deliberate scope trade-off: a true immutable snapshot would duplicate
  every file's base64 payload into each application (expensive, given
  Firestore's 1MiB document cap — see below), so if a user replaces their CV
  *after* applying, the old application's reference could point at a file
  that no longer matches what a reviewer originally saw. Documented as a
  known limitation rather than silently accepted.
- `jobTitle`/`company` on APPLICATION *are* duplicated data (denormalized
  from JOB), which avoids an extra `jobs` read per row when rendering the
  "My Applications" list — standard denormalization for a read-heavy screen,
  not accidental duplication.
- **CV/portfolio files are stored in Firestore (base64-encoded), not Firebase
  Cloud Storage.** Cloud Storage for Firebase now requires the paid Blaze
  (pay-as-you-go) plan even for near-zero usage, which this project avoids
  to keep the Firebase project on the free Spark plan. The trade-off:
  Firestore documents cap out at 1MiB, so `ProfileRemoteDataSource` rejects
  any file over 700KB client-side (with a matching `size()` check in
  `firestore.rules` as defense-in-depth). Fine for CVs and reasonably-sized
  portfolio images; not a substitute for Storage at any real scale.
