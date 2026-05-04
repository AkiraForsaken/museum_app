# SOFTWARE REQUIREMENTS SPECIFICATION (SRS)
**Project Name:** Museum Companion App  
**Document Version:** 1.0  
**Last Updated:** May 2, 2026

---

## 1. Introduction

### 1.1 Purpose

The Museum Companion App is a mobile application designed to transform museum visits into active and immersive interactive experiences. The application delivers rich digital content—including audio narratives, video tours, and interactive multimedia—while providing guided discovery through gamified quests, progress tracking, and reward mechanisms. By leveraging mobile technology, the app bridges the gap between traditional museum experiences and modern digital engagement, making cultural exploration more accessible, engaging, and memorable for diverse audiences.

### 1.2 Product Scope

This mobile application provides highly adaptable digital content, transcending the limitations of traditional physical information labels, and offers clear guidance while creating strong motivation to encourage deeper exploration.

## 2. Overall Description

### 2.1 Current Challenges

The Museum Companion App addresses several critical barriers to museum engagement:

- **Passive Experience Model:** Traditional museum environments often fail to capture active visitor participation, resulting in superficial engagement and minimal knowledge retention.
- **Youth Perception Gap:** Young visitors (ages 16-24) frequently perceive museums as "boring, imposing, and irrelevant" institutions lacking connection to their contemporary lives and digital preferences.
- **Academic Content Overload:** Dense, scholarly text-heavy exhibits exhaust visitors and diminish comprehension and memory retention for non-specialist audiences.
- **Limited Interactive Elements:** Current museums lack gamification mechanisms that motivate exploration and reward discovery.
- **Navigation Friction:** Physical wayfinding challenges and lack of real-time positioning impede visitor navigation through complex exhibition layouts.

### 2.2 Target Users

#### User Segment 1: Casual Visitors
- **Demographics:** General public visiting museums for leisure (ages 12-65+)
- **Motivations:** Entertainment, cultural exploration, family bonding
- **Needs:** Clear navigation, engaging content, entertainment value

#### User Segment 2: Students and Academic Groups
- **Demographics:** School groups, university students (ages 12-24)
- **Motivations:** Educational value, interactive learning, social experience
- **Needs:** Structured learning paths, knowledge-based challenges, group coordination

#### User Segment 3: Museum Administrators and Content Managers
- **Demographics:** Museum staff, directors, curatorial teams
- **Motivations:** Visitor analytics, content management, operational efficiency
- **Needs:** Admin dashboard, analytics reporting, content management tools

### 2.3 Competitive Analysis

| Competitor | Key Features | Strengths | Weaknesses |
|---|---|---|---|
| **iMuseum VFA** | High-resolution interface, iBeacon indoor positioning, color-coded maps, 8-language audio guides | Advanced positioning technology, multilingual support, rich UI design | Friction barriers: Requires 50,000 VND fee + physical voucher scanning; disrupts onboarding flow |
| **Hanoi Museum Audioguide** | Smooth user flow, multilingual (VN, EN, KR), practical offline access | Excellent UX, offline functionality, language coverage | Lacks deep interactivity and gamification elements; limited engagement mechanisms |
| **Museum Companion App** (Proposed) | Gamified quests, reward systems, real-time engagement, flexible modes (Basic & Game) | Low friction onboarding, engagement-focused design, dual experience modes | [Requires development] |

---

## 3. Functional Requirements

### 3.1 Use Cases and Primary Features

#### UC-001: View Room Details
- **Actor:** Casual Visitor, Student
- **Description:** Users explore individual exhibition rooms, discovering their themes, curated descriptions, and featured artifact collections.
- **Precondition:** User is authenticated and located in or navigated to an exhibition room.
- **Postcondition:** Room information is displayed with interactive elements accessible; MVP Room screen has only 2 tabs: **Info** and **Artifacts**.
- **Flow:** Museum Map → Select Room → Display Room Details (Theme, Description, Artifact List). QR supports 4-char code (`room:UNIV`) and legacy long-form (`room:room-universe-stars`).
*Caption: payload resolution for room/artifact QR in MVP.*
```mermaid
flowchart TD
  A[Payload room:UNIV] --> B{Match room/artifact prefix}
  B -->|room| C[Lookup short code map]
  C -->|found| D[Resolve to Room.id]
  C -->|missing| E[Fallback raw legacy id]
  B -->|artifact| F[Lookup artifact short code map]
  F -->|found| G[Resolve to Artifact.id]
  F -->|missing| H[Fallback raw legacy id]
```

#### UC-002: View Artifact Details
- **Actor:** Casual Visitor, Student
- **Description:** Users access comprehensive information about historical significance, origins, cultural context, and detailed descriptions of individual artifacts.
- **Precondition:** User has navigated to an artifact or quest targeting an artifact.
- **Postcondition:** Full artifact information panel is displayed with multimedia content (images, audio, video).
- **Flow:** From Room Details → Select Artifact → Display Artifact Details Panel

#### UC-003: Play Quest (Game Mode)
- **Actor:** Casual Visitor, Student
- **Description:** Users engage in interactive challenges and discovery missions while exploring the museum. Quests provide structured guidance and learning objectives.
- **Precondition:** User has selected Game Mode during onboarding.
- **Postcondition:** Quest progress is tracked; challenge completion can auto-mark matching quest target to 100% progress.
- **Flow:** Game Mode → Browse Available Quests → Accept Quest → Navigate to Quest Location → Complete Quest Objectives → Receive Reward

#### UC-004: View Museum Map
- **Actor:** Casual Visitor, Student, Administrator
- **Description:** Users access interactive museum layout maps to locate exhibition rooms, artifacts, facilities, and navigation waypoints.
- **Precondition:** User is in the application.
- **Postcondition:** Zoomable map with search functionality is displayed.
- **Flow:** Main Screen → Access Map → Search/Navigate → Display Location & Directions
- **Adventure entry:** the map surfaces a brand pill button — `View All Missions` (when an active quest exists) or `Browse Adventure Missions` (otherwise) — at the bottom of the room list, routing to `/quests`. This lets Basic-mode users discover the adventure flow and Adventure users jump back to the mission list without navigating away to Home.
- **Auto-discovery on visit:** entering a room (`/rooms/:id`) calls `markRoomVisited`, and opening any artifact detail or scan-artifact landing calls `markArtifactVisited`. Both feed back into UC-008 quest progress and UC-010 mission step state.

#### UC-005: Claim Reward
- **Actor:** Casual Visitor, Student
- **Description:** Users collect points, badges, or digital rewards upon completing quests, milestones, or achievement objectives.
- **Precondition:** User has completed a quest or achievement requirement.
- **Postcondition:** Reward is added to user profile; notification is displayed.
- **Flow:** Quest Completion → Automatic Reward Validation → Display Reward Notification → Update User Score & Inventory

#### UC-006: Manage User Profile
- **Actor:** Casual Visitor, Student, Administrator
- **Description:** Users view and manage their profile information, progress statistics, collected rewards, and achievement history.
- **Precondition:** User is authenticated.
- **Postcondition:** Profile dashboard displays all user data and statistics; profile is bootstrapped per authenticated UID in repository.
- **Flow:** Access Profile → View Personal Stats, Rewards, Achievements → Edit Profile (if applicable)
*Caption: auth state drives per-UID profile resolution before UI render.*
```mermaid
flowchart LR
  A[Firebase Auth User] --> B[InMemoryMuseumRepository seed(uid)]
  B --> C[Profile map keyed by uid]
  C --> D[currentUserProvider]
  D --> E[ProfileScreen]
```

#### UC-007: Manage Content (Admin Only)
- **Actor:** Administrator
- **Description:** Museum administrators upload, edit, and manage exhibition content, quest definitions, and multimedia assets.
- **Precondition:** User has administrator credentials.
- **Postcondition:** Content changes are published to the live system.
- **Flow:** Admin Dashboard → Content Manager → Create/Edit/Delete Content → Publish Changes

#### UC-008: Challenge / Quiz
- **Actor:** Casual Visitor, Student
- **Description:** Users answer artifact challenge questions to earn points.
- **Precondition:** User opens a challenge from a scanned/selected artifact.
- **Postcondition:** `totalPoints += pointsEarned`; visited artifact is marked; if artifact matches active quest target then quest `progress = 1.0` and the result sheet surfaces a `Complete Mission →` CTA that routes to `/quests/:id/complete`. Room-only quests (no `targetArtifactId`) progress fractionally: `progress = visitedInRoom / totalInRoom`; the quest only completes once **all** artifacts in the target room have been visited. The Room-screen `Complete Mission` shortcut is gated on `progress >= 1.0` to prevent users from skipping artifact scans.
- **Flow:** Artifact Challenge → Submit Answers → Repo scores + updates profile/quest → Result Sheet (mission-aware CTA)
*Caption: submit challenge updates points + quest progress; result sheet routes to Mission Summary when target matches.*
```mermaid
sequenceDiagram
  actor U as User
  participant C as ChallengeScreen
  participant R as Repository
  participant T as TaskSummaryScreen
  U->>C: Submit answers
  C->>R: submitChallengeAnswer()
  R->>R: totalPoints += pointsEarned
  R->>R: markArtifactVisited()
  R-->>C: ChallengeAttempt
  alt artifact matches active quest target
    C->>U: ResultSheet [Complete Mission →]
    U->>T: tap → /quests/:id/complete
    T->>R: completeQuest()
    R->>R: totalPoints += rewardPoints
  else no match
    C->>U: ResultSheet [Done | Try Again]
  end
```

#### UC-010: Mission Step Guidance
- **Actor:** Visitor in Game Mode (active quest accepted)
- **Description:** Each screen along the adventure flow surfaces the **current mission step**, a **scan hint**, and a **next-step preview**, so the user is never wondering "what now?". The repository tracks visited rooms + visited artifacts per uid; mission steps are derived (not stored) from quest target + visited sets + room/artifact code maps. Visits are auto-recorded on screen entry: opening `/rooms/:id` calls `markRoomVisited`; opening `/scan/artifact/:id` or `/artifacts/:id` calls `markArtifactVisited`. The intermediate `/scan/room/:id` confirmation screen does NOT mark the room as visited (entry must be intentional via the `Enter Room` action) and does NOT render the mission guide to avoid showing a next-step hint before the user actually enters the room.
- **Step model:**
  - Step 1: `Reach <RoomName>` — hint `room:<CODE>` (e.g. `room:BANG`).
  - For artifact-target quests: step 2 = `Scan <ArtifactName>` (hint `artifact:<CODE>`); optional step 3 = `Take Bonus Challenge`.
  - For room-only quests: step 2..N = `Scan <ArtifactName>` for every artifact in the target room.
- **Surface points:** Quest screen, /scan (dark variant + Abandon link, **compact** to avoid overlapping the scan-overlay labels — hides Next preview + step CTA), /scan/room/:id, /rooms/:id, /artifacts/:id.
- **Step CTA button:** each in-progress step renders a context-aware action button:
  - `reachRoom` / `scanArtifact` → **Open Scan** (`qr_code_scanner` icon) → pushes `/scan`.
  - `takeChallenge` → **Take Challenge** (`psychology` icon) → pushes `/challenges/<artifactId>`.
  - The button auto-hides when the user is already on the action's destination (e.g. while on `/scan` itself the `Open Scan` CTA collapses to nothing).
- **Postcondition:** When all steps `done` → guide collapses into a compact "All steps complete!" card with a `Complete →` button routing to `/quests/:id/complete`.

*Caption: mission step derivation pipeline.*
```mermaid
flowchart LR
  Q[ActiveQuest] --> D[deriveMissionSteps]
  V1[visitedRoomIds] --> D
  V2[visitedArtifactIds] --> D
  RA[artifactsByRoom of target] --> D
  CM[room/artifact code maps] --> D
  D --> S[List of MissionStep]
  S --> G[MissionGuideCard widget]
  G --> Sc[Scan / Room / Artifact / Quest screens]
```

#### UC-009: Adventure Mode Scan UX
- **Actor:** Casual Visitor in Game Mode
- **Description:** Scan flow surfaces an active mission overlay so the user knows the current target and can abandon without dead-locking.
- **Precondition:** `activeQuest != null` (user accepted a quest).
- **Postcondition:** User sees the target artifact/room name + location while scanning; tapping `Abandon` resets the quest to `available` and clears the active quest.
- **Components:**
  - **MissionBanner** (Scan screen): brand-tinted card pinned below the topbar — eyebrow `MISSION ACTIVE`, target line `Find: <artifactName>` or `Reach: <roomName>`, location subtitle, trailing `Abandon` link.
  - **Quest Checkpoint variant** (Scan Artifact screen): brand banner with flag icon `Quest Checkpoint Found!` replaces the green success banner when the scanned artifact matches `activeQuest.targetArtifactId`. CTAs collapse to two: `Take Challenge (+150 bonus pts)` (primary) and `Mark as Discovered` (secondary).
  - **Quest screen mission button**: 4 states reflecting `(quest.status, quest.progress)` — `Start Mission` / `Continue Mission` / `Complete Mission ✓` (success color) / `Mission Completed` (disabled).

*Caption: Adventure scan branches by activeQuest presence + target match.*
```mermaid
flowchart TD
  S[/scan opened/] --> Q{activeQuest != null?}
  Q -->|No| N[Plain scan UI - Basic mode]
  Q -->|Yes| M[Render MissionBanner brand]
  M --> Sc[Scan/manual entry]
  Sc --> R{room: or artifact:?}
  R -->|room: legacy or short code| RR[/scan/room/&lt;id&gt;/]
  R -->|artifact:| AR{matches target?}
  AR -->|Yes| QC[Quest Checkpoint variant - 2 CTAs]
  AR -->|No| AN[Plain artifact landing - 3 CTAs]
  QC --> Tc[Take Challenge - +150 bonus]
  QC --> Md[Mark as Discovered]
  Tc --> CR[Challenge ResultSheet]
  CR --> Cm[Complete Mission &rarr; /quests/:id/complete]
  Md --> Cm
```

#### Auth: Forgot Password (MVP)
- **Trigger:** `FORGOT PASSWORD?` link on the Login screen.
- **Flow:** Opens a confirmation dialog with the email pre-filled from the login form (still editable). User confirms via `Send reset link` → `FirebaseAuth.sendPasswordResetEmail(email)` → on success the dialog closes and a SnackBar shows **`Reset link sent — check your email`**. On `FirebaseAuthException` the SnackBar surfaces the Firebase message and the dialog stays open for retry.
- **Email infra:** Firebase built-in reset email (sender `noreply@<projectId>.firebaseapp.com`). No SMTP setup required for MVP.
- **Desktop preview guard:** Linux/macOS desktop has no `firebase_auth` plugin, so `AuthService.sendPasswordReset` throws `UnsupportedError` instead of silently no-oping. The dialog catches it and surfaces a clear message ("Run on Web/Android/iOS to send a real reset email"), preventing false-positive UX.

*Caption: forgot-password popup with editable email + Firebase delegation.*
```mermaid
sequenceDiagram
  actor U as User
  participant L as LoginScreen
  participant D as ResetDialog
  participant F as FirebaseAuth
  U->>L: Tap Forgot Password?
  L->>D: open dialog (email prefilled)
  U->>D: confirm / edit email
  U->>D: Send reset link
  alt desktop preview
    D-->>U: SnackBar: "Run on Web/Android/iOS"
  else real platform
    D->>F: sendPasswordResetEmail(email)
    alt success
      F-->>D: ok
      D-->>U: SnackBar: "Reset link sent — check your email"
    else FirebaseAuthException
      F-->>D: error
      D-->>U: SnackBar with error message (dialog stays open)
    end
  end
```

### 3.2 Use Case Diagram
Link draw.io:
https://app.diagrams.net/#G1Cc-_rln8ZPLkrqAw6qJF1kEGI4UgzmLN#%7B"pageId"%3A"ZKrFEMDPxJCz0tQ91tzx"%7D

Code PlantUML:
``
@startuml
left to right direction
skinparam packageStyle rectangle

actor "👤 User" as User
actor "👨‍💼 Administrator" as Admin

rectangle "Museum Companion App" {
    usecase "View Room Details" as UC1
    usecase "View Artifact Details" as UC2
    usecase "Play Quest" as UC3
    usecase "View Museum Map" as UC4
    usecase "Claim Reward" as UC5
    usecase "Manage Profile" as UC6
    usecase "Manage Content" as UC7
    usecase "Register/Login" as UC8
    usecase "Select Mode" as UC9
}

' Relationships for User
User --> UC1
User --> UC2
User --> UC3
User --> UC4
User --> UC5
User --> UC6
User --> UC8
User --> UC9

' Relationships for Admin
Admin --> UC4
Admin --> UC6
Admin --> UC7
Admin --> UC8

' Internal Use Case Relationships
UC3 ..> UC5 : <<triggers>>
UC1 ..> UC2 : <<navigates to>>
UC4 ..> UC1 : <<facilitates>>

@enduml
```
### 3.3 Application Flow Architecture

#### Onboarding Flow
```
Welcome Screen → User Registration/Login → Mode Selection (Basic Mode / Game Mode) → Home Screen
```

#### Basic Mode User Journey
```
Home Screen → View Museum Map → Select Exhibition Room → View Room Details → Select Artifact → View Artifact Details → Access Audio Guide
```

#### Game Mode User Journey
```
Home → Quests → Accept Quest → /scan (with MissionBanner) → scan target artifact
  → /scan/artifact/:id (Quest Checkpoint variant)
  → branch:  Take Challenge (+150 bonus)  OR  Mark as Discovered
  → both converge at /quests/:id/complete (TaskSummary, +500pt + badge)
  → Continue to Next Mission
```
Two completion paths converge at Mission Summary. The quest screen button reflects state: `Start` → `Continue` → `Complete Mission` (success-color when `progress=1.0`).

*Caption: end-to-end game mode flow with both convergent paths.*
```mermaid
flowchart TD
  A[Accept Quest - status=inProgress] --> B[/scan with MissionBanner/]
  B --> C[Scan artifact target]
  C --> D[/scan/artifact/:id - Checkpoint variant/]
  D --> E{User choice}
  E -->|Take Challenge| F[Submit answers]
  F --> G[+150 pts, markArtifactVisited]
  G --> H[Result Sheet: Complete Mission &rarr;]
  E -->|Mark as Discovered| I[markArtifactVisited]
  H --> J[/quests/:id/complete/]
  I --> J
  J --> K[completeQuest: +500 pts + badge]
  K --> L[Profile updated, Next Mission]
```

#### Administrator Workflow
```
Admin Login → Admin Dashboard → Content Management → Create/Edit/Publish Content → View Analytics → Manage User Data
```
---

## 4. Non-Functional Requirements & Interface Design Specification

### 4.1 System Design Objectives

#### Usability (System Accessibility)
- **Objective:** Create an intuitive interface that requires minimal learning curve for new users.
- **Target Metric:** Users achieve core functionality (accessing room details) within 30 seconds of app launch.
- **Implementation:** Clear visual hierarchy, consistent navigation patterns, contextual help tooltips.

#### User Engagement (Experience Quality)
- **Objective:** Deliver real-time feedback to sustain user motivation and satisfaction.
- **Target Metric:** Minimum 15-minute average session duration; 70%+ quest completion rate.
- **Implementation:** Instant reward notifications, progress indicators, achievement badges, streak tracking.

#### Accessibility (Inclusive Design)
- **Objective:** Ensure usability across diverse user populations including those with disabilities.
- **Target Metric:** WCAG 2.1 AA compliance; support for screen readers and voice control.
- **Implementation:** High contrast mode, adjustable font sizes, color-blind friendly palette, multilingual support (minimum English, Vietnamese, Korean).

#### Performance (Responsiveness)
- **Objective:** Maintain smooth user experience across network conditions and device capabilities.
- **Target Metric:** Page load time <1.5 seconds on 4G; offline-first architecture for core content.
- **Implementation:** Progressive image loading, lazy content rendering, efficient caching strategies.

#### Reliability (System Stability)
- **Objective:** Minimize disruptions to user experience.
- **Target Metric:** 99.5% uptime; graceful degradation in low-connectivity environments.
- **Implementation:** Offline data persistence, error recovery mechanisms, background sync.
- **MVP note:** current app state is in-memory only (per-account map keyed by Firebase UID); Firestore persistence is tracked as post-MVP backlog.

### 4.2 System Design Style Guide

#### 4.2.1 Color Palette (60-30-10 Rule)

| Category | Usage | Color Code | RGB Values | Application |
|---|---|---|---|---|
| **Dominant (60%)** | Background, Neutral Spaces | #E6ECF8 / #FFFFFF | 230,236,248 / 255,255,255 | Page backgrounds, card backgrounds |
| **Secondary (30%)** | Structure, Information Hierarchy | #818689 | 129,134,137 | Text, dividers, secondary buttons, icons |
| **Accent (10%)** | Call-to-Action, Interactive Elements | #3650BE | 54,80,190 | Primary buttons, links, reward notifications, quest highlights |
| **Supporting** | Status & Feedback | #DC3545 (Error) / #28A745 (Success) / #FFC107 (Warning) | — | Validation messages, alerts |

#### 4.2.2 Typography Strategy

| Element | Font Family | Size | Weight | Line Height | Use Case |
|---|---|---|---|---|---|
| **Page Title** | Manrope | 36px | Bold (700) | 1.2 | Main screen headings |
| **Section Header** | Manrope | 24px | Medium (500) | 1.3 | Room titles, quest names |
| **Subheader** | Manrope | 20px | Medium (500) | 1.4 | Component titles |
| **Body Text** | Inter | 16px | Light (300) | 1.6 | Primary content, descriptions |
| **Secondary Text** | Inter | 14px | Light (300) | 1.5 | Metadata, timestamps |
| **Button Text** | Inter | 14px | Medium (500) | 1.5 | Call-to-action labels |
| **Caption** | Inter | 12px | Light (300) | 1.4 | Helper text, badges |

**Rationale:** 
- Manrope creates elegant, artistic visual hierarchy for headers
- Inter optimizes digital readability, reduces cognitive load for body content
- Light weights minimize visual fatigue during extended usage

#### 4.2.3 Safe Zone & Layout Architecture

##### Immersive Layer (Full-Bleed Content)
- **Definition:** Background images, video content, atmospheric visuals
- **Behavior:** Extends to all device edges (bleeds) for maximum visual impact
- **Purpose:** Create cinematic, museum-like experience
- **Constraints:** No critical UI elements positioned here

##### Interactive Layer (Safe Zone Protected)
- **Safe Zone Specification:** 
  - **Top Margin:** 16px + System Status Bar Height (typically 24-44px on mobile)
  - **Bottom Margin:** 16px + Navigation Bar Height (typically 49-80px)
  - **Side Margins:** 16px on both left and right
  - **Dynamic Padding:** Adjusts automatically for notches, camera cutouts (Dynamic Island)

- **Protected Elements:** All buttons, text, interactive controls must remain within safe zone
- **Core Navigation Elements:** Back button, Audio Guide toggle, Menu access points

- **Layout Grid:** 12-column responsive grid system
  - Mobile (0-375px): 4-column effective grid
  - Tablet (376-768px): 8-column effective grid
  - Desktop (769px+): 12-column full grid

#### 4.2.4 Component Design Specifications

| Component | Specification | Visual Details |
|---|---|---|
| **Primary Button** | Background: #3650BE, Radius: 8px, Padding: 12px 20px, Shadow: 0 2px 8px rgba(54,80,190,0.2) | Hover: Darken 10% / Press: Scale 0.95 |
| **Secondary Button** | Outline: 2px #818689, Background: Transparent, Radius: 8px | Hover: Light gray background (opacity 0.1) |
| **Card Container** | Background: #FFFFFF, Radius: 12px, Shadow: 0 4px 12px rgba(0,0,0,0.08) | Padding: 16px, Margin-bottom: 12px |
| **Input Field** | Border: 2px #E6ECF8, Radius: 6px, Focus: Border #3650BE, Padding: 12px | Error state: Border #DC3545 |
| **Navigation Bar** | Position: Bottom fixed, Background: #FFFFFF, Border-top: 1px #E6ECF8 | Height: 65px + safe area |

#### 4.2.5 Spacing System (8px Base Unit)

- **Micro:** 4px (between inline elements)
- **Extra Small:** 8px (between related components)
- **Small:** 16px (section padding, minor spacing)
- **Medium:** 24px (between major content blocks)
- **Large:** 32px (page-level spacing)
- **Extra Large:** 48px (between major sections)

#### 4.2.6 Responsive Breakpoints

| Breakpoint | Screen Size | Layout Columns | Use Case |
|---|---|---|---|
| **xs** | < 360px | 4 | Compact phones |
| **sm** | 360px - 412px | 4 | Standard phones |
| **md** | 412px - 768px | 8 | Large phones / Tablets |
| **lg** | 768px - 1024px | 12 | Large tablets |
| **xl** | > 1024px | 12 | Desktop / Web view |---

## 5. Constraints & Acceptance Criteria

### 5.1 Technical Constraints

#### Platform & Device Constraints
- **Mobile Platforms:** Native support for iOS 13.0+ and Android 8.0+
- **Screen Sizes:** Support minimum 320px to maximum 1280px width
- **Network:** Optimized for 4G LTE; graceful degradation on 3G and offline scenarios
- **Storage:** Minimum 150MB free space for app + offline content cache
- **RAM:** Target minimum 2GB RAM; optimize for devices with 2-4GB
- **Processor:** Support devices with ARM v7 architecture and higher

#### Network & Connectivity Constraints
- **Intermittent Connectivity:** Museum environments frequently have poor Wi-Fi coverage; must support offline-first architecture
- **Data Usage:** Optimize for 500MB+ monthly data usage limits
- **API Response Times:** Server endpoints must respond within 2 seconds (p95)
- **Offline Functionality:** Core content (room info, artifacts, quests) must be available offline
- **Sync Strategy:** Automatic background sync when connectivity restored

#### UI/UX Constraints
- **Hardware Button Accessibility:** Critical navigation buttons (Back, Audio Guide) must never be obscured by:
  - Camera notches / Dynamic Island / Punch hole cameras
  - System status indicators
  - Home gesture indicators
  - Notch bottom tabs (Apple/Android safe zones)

- **Safe Zone Compliance:** All interactive elements must remain within OS-defined safe zones with minimum 16px margin

- **Text Readability:** Minimum contrast ratio of 4.5:1 (WCAG AA) for body text; 3:1 for large text

- **Button Target Size:** Minimum 44x44 points (iOS) / 48x48 dp (Android) for touch targets

#### Design Consistency Constraints
- **Typography Enforcement:** Must use specified font families (Manrope, Inter); substitution only via system fallbacks
- **Color Palette Fidelity:** Color values must not deviate >5% from specification (exception: accessibility modes)
- **Component Library:** All UI components must derive from approved design system specifications

### 5.2 Functional Constraints

- **Offline Content Limit:** Maximum 500MB of cached content per user profile
- **Real-Time Synchronization:** Quest completion data must sync within 30 seconds of completion
- **Concurrent User Sessions:** Only one active session per user account; new login terminates previous session
- **Content Versioning:** Support minimum 3 previous versions of exhibition content for rollback

### 5.3 Acceptance Criteria

#### AC-001: Onboarding Flow Completion
- **Requirement:** System successfully navigates users through complete onboarding sequence
- **Criteria:**
  - ✓ Welcome page displays on first app launch
  - ✓ Registration/login flow completes in <2 minutes for new users
  - ✓ Mode selection screen (Basic/Game) displays immediately post-authentication
  - ✓ First screen of selected mode loads within 1.5 seconds
  - **Test Case:** New user account registration → mode selection → home screen access

#### AC-002: Artifact Display & Safe Zone Protection
- **Requirement:** Artifact images display immersively while maintaining UI element protection
- **Criteria:**
  - ✓ Artifact images render full-bleed to screen edges (100% viewport width/height)
  - ✓ All interactive text and buttons positioned strictly within safe zones
  - ✓ Safe zone compliance verified on devices with notches/Dynamic Island
  - ✓ No text truncation or clipping in landscape orientation
  - ✓ Minimum 16px margin from device edges for all controls
  - **Test Devices:** iPhone 12 Pro Max (notch), Pixel 6 Pro (punch hole), Samsung Galaxy Tab (no notch)

#### AC-003: Real-Time Reward Notification & Score Update
- **Requirement:** Game mode reward system provides immediate feedback upon quest completion
- **Criteria:**
  - ✓ Quest completion triggers automatic reward validation (<500ms delay)
  - ✓ Reward notification displays within 1 second of quest completion
  - ✓ Total score updates immediately in UI and persists to server
  - ✓ Reward animation plays smoothly (60fps minimum)
  - ✓ Multiple simultaneous rewards handled without queue delays
  - ✓ Offline completion queues for sync once connectivity restored
  - **Test Case:** Complete 5 consecutive quests; verify reward notifications and final score accuracy

#### AC-004: Page Response Performance
- **Requirement:** Consistent responsive interaction across the application
- **Criteria:**
  - ✓ Page load time <1.5 seconds on 4G network (measured from page initiation to full content render)
  - ✓ Network requests optimized; maximum 3 concurrent requests per view
  - ✓ Images compressed to <200KB per artifact image (original resolution maintained through progressive loading)
  - ✓ Local database queries complete within <100ms
  - ✓ Frame rate never drops below 50fps during scroll/animation
  - **Test Methodology:** Load on real devices using Network Link Conditioner; measure with DevTools performance profiler

#### AC-005: Museum Map Navigation
- **Requirement:** Users effectively locate and navigate to exhibition spaces
- **Criteria:**
  - ✓ Map loads and displays all rooms within 2 seconds
  - ✓ Search functionality returns results within 1 second
  - ✓ Room location markers accurately reflect museum floor plan geometry (within ±2 meters for indoor positioning)
  - ✓ Pinch-to-zoom functions smoothly across 1x to 3x magnification
  - ✓ Offline map cache updates automatically when online
  - **Test Case:** Search for specific room → navigate using directions → verify indoor positioning accuracy

#### AC-006: Offline Content Availability
- **Requirement:** Core content accessible without internet connection
- **Criteria:**
  - ✓ Room descriptions, artifact info, and quest definitions available offline
  - ✓ Audio files (if <50MB per quest) cached for offline playback
  - ✓ Offline cache requires <500MB total storage space
  - ✓ Automatic cache refresh when online with ≥5MB bandwidth available
  - ✓ Clear indication of offline vs. online content status
  - **Test Case:** Disable network connectivity → access previously viewed room → verify all information displays

#### AC-007: Cross-Platform Consistency
- **Requirement:** Consistent user experience across iOS and Android
- **Criteria:**
  - ✓ All features functional on both platforms
  - ✓ UI layout responsive to both platforms' design guidelines
  - ✓ Performance metrics within ±10% between platforms
  - ✓ Feature parity except where platform-specific APIs unavoidable
  - **Test Devices:** Minimum iOS (iPhone 13) and Android (Pixel 5a)

#### AC-008: Accessibility Compliance
- **Requirement:** Application meets WCAG 2.1 Level AA accessibility standards
- **Criteria:**
  - ✓ All images include descriptive alt text
  - ✓ Color not sole method of information conveyance (text labels required)
  - ✓ Screen reader navigation functions correctly through all screens
  - ✓ Text resizing up to 200% supported without loss of functionality
  - ✓ High contrast mode available; minimum 4.5:1 contrast ratio maintained
  - ✓ Touch targets minimum 44x44 points (iOS) / 48x48 dp (Android)
  - **Testing Tool:** Axe DevTools, WAVE, screen reader (NVDA/JAWS)

#### AC-009: Data Security & Privacy
- **Requirement:** User data protected according to privacy regulations
- **Criteria:**
  - ✓ All data transmission encrypted (TLS 1.3 minimum)
  - ✓ User credentials stored with bcrypt hashing (minimum 12 rounds)
  - ✓ Local database encrypted using SQLite encryption
  - ✓ GDPR compliance: User data deletion functionality implemented
  - ✓ No third-party analytics without explicit user consent
  - **Verification:** Security audit + compliance checklist review

#### AC-010: Multilingual Support
- **Requirement:** Application supports multiple languages with cultural adaptation
- **Criteria:**
  - ✓ Minimum 3 languages: English, Vietnamese, Korean
  - ✓ RTL (right-to-left) language support if Arabic/Farsi added
  - ✓ Date/time/number formatting localized per language
  - ✓ Audio guide content available in supported languages
  - **Test Case:** Switch language in settings → verify all UI text updates → check content localization

---
