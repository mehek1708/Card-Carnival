# *Card Carnival*

<table>
<tr>
<td width="45%" valign="top">
<img src="card-carnival.jpg" width="100%" alt="Card Carnival Homepage">
</td>
<td width="55%" valign="top">
<h3>Project Overview</h3>
An interactive, cross-platform card gaming application developed for Kiwanis International to support donor engagement through gamification.

The application combines customizable visual themes, interactive gameplay, and multiple playing modes to deliver an engaging user experience.
</td>
</tr>
</table>

## Project at a Glance

| Category | Details |
|---|---|
| Organization | Kiwanis International |
| Development | Independent, end-to-end |
| Stakeholders | 3 |
| Application Type | Cross-platform gaming application |
| Framework | Flutter |
| Language | Dart |
| Project Status | Development completed and submitted to supervisor |
| Project Focus | Product Management, Solution Design, Gamification |

## Problem Statement

Fundraising initiatives depend heavily on participant engagement and meaningful interactions.

Card Carnival was designed to explore how interactive digital experiences could complement traditional fundraising activities and strengthen participant engagement.

## My Role and Responsibilities

I independently managed the product development lifecycle, from stakeholder requirements to technical implementation and supervisor handoff.

My responsibilities included:

- Stakeholder consultation and requirements gathering
- Product concept development
- Feature definition and prioritization
- User experience and interface design
- Application architecture
- Gameplay logic development
- Cross-platform implementation
- Technical delivery and stakeholder handoff

## Product Objectives

- Create an engaging interactive experience.
- Support individual and group participation.
- Provide customizable gameplay options.
- Develop a reusable, theme-based application.
- Align product functionality with organizational objectives.
- Support future expansion without redesigning the entire application.

## Key Features

### 1. Multiple Gameplay Modes

- **Solo Mode:** Play against a computer-controlled opponent.
- **Pass-and-Play:** Support two to four players on a shared device.
- **Online Multiplayer:** Planned future functionality.

### 2. Customizable Visual Themes

The application supports six distinct card themes:

- The Royal
- Easter
- Summer
- Halloween
- Christmas
- Forest

The theme-based design allows the experience to be adapted to different seasons and occasions.

### 3. Configurable Gameplay

Players can personalize their experience through:

- Player count selection
- Custom player names
- Quick mode — 10 minutes per player
- Standard mode — 15 minutes per player
- Relaxed mode — no timer

### 4. Interactive User Experience

- Animated homepage
- Dynamic theme-based backgrounds
- Rotating card previews
- Responsive interface
- Integrated game rules
- Personalized multiplayer setup

## Solution Architecture

The application follows a modular Flutter architecture, separating user interfaces, gameplay functionality, theme data, and visual assets.

```mermaid
flowchart TD
    A[Player] --> B[Flutter Application]
    B --> C[Homepage and Game Configuration]
    B --> D[Game Rules]
    C --> E[Gameplay Interface]
    C --> F[Theme Management]
    E --> G[Solo Bot Mode]
    E --> H[Local Multiplayer]
    E --> I[Timer Configuration]
    F --> J[Theme Data and Card Models]
    J --> K[Card Image Assets]
```

## Technology Stack

| Layer | Technology |
|---|---|
| Application Framework | Flutter |
| Programming Language | Dart |
| User Interface | Material Design 3 |
| Typography | Google Fonts |
| State Management | Flutter Stateful Widgets |
| Visual Assets | Local Card Image Assets |
| Version Control | Git and GitHub |

## Repository Structure

```text
Card-Carnival/
├── assets/
│   └── card_images/
├── lib/
│   ├── data/
│   ├── models/
│   ├── screens/
│   └── main.dart
├── test/
├── android/
├── ios/
├── web/
├── macos/
├── windows/
├── linux/
└── pubspec.yaml
```

## Architectural Decisions and Trade-offs

| Design Decision | Benefit | Consideration |
|---|---|---|
| Flutter | Shared cross-platform codebase | Platform-specific validation remains necessary |
| Modular theme architecture | Reusable and customizable visual experiences | Additional themes require supporting assets |
| Local multiplayer | Supports group participation without network infrastructure | Players must share a device |
| Solo bot mode | Enables independent gameplay | Opponent behavior can be improved |
| Configurable timers | Supports different playing preferences | Requires consistent game-state management |
| Local assets | Simplifies asset management | Additional themes increase application size |

## Product Delivery

The project covered the following stages:

1. Stakeholder consultation
2. Product concept and requirements definition
3. Feature planning and prioritization
4. Interface and application architecture design
5. Gameplay implementation
6. Product refinement
7. Supervisor handoff

## Business Value

Card Carnival was designed to support:

| Area | Intended Benefit |
|---|---|
| Participant Engagement | Interactive digital experiences |
| Fundraising Support | Additional opportunities for donor engagement |
| Accessibility | Individual and group gameplay options |
| Flexibility | Seasonal and occasion-specific themes |
| Maintainability | Modular application structure |
| Future Expansion | Foundation for additional playing modes |

During my engagement with Kiwanis International, a 4% increase in donations was reported. The application's direct contribution to this outcome has not been independently verified.

## Local Development

### Prerequisites

- Flutter SDK
- Dart SDK compatible with the project configuration
- Git

### Installation

```bash
git clone https://github.com/mehek1708/Card-Carnival.git
cd Card-Carnival
flutter pub get
```

### Run the Application

```bash
flutter run
```

For browser-based development:

```bash
flutter run -d chrome
```

### Testing and Code Analysis

```bash
flutter test
flutter analyze
```

## Future Considerations

- Online multiplayer functionality
- Additional card themes
- Improved computer opponent behavior
- Gameplay analytics
- Participant feedback collection
- Evaluation of fundraising engagement
- Platform-specific release validation

## Project Status

The application was independently developed and delivered to my supervisor at Kiwanis International.

Public deployment and adoption status remain unconfirmed.

## Author

**Mahek Patel**

Independent Product Developer

M.S. Information Technology Management — Northwest University

Focus Areas: Product Management, Technical Program Management, Solutions Architecture, and Technical Delivery.

[Portfolio](https://mehekp.com/) |
[GitHub](https://github.com/mehek1708)
