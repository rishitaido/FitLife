# AGENTS.md

## Project Overview

This project is a native iOS SwiftUI app called LiftOS.

LiftOS is a personal workout tracker inspired by Hevy, but it is not a clone. The goal is to help the user track workouts, build custom splits, monitor progressive overload, and eventually combine workout data with Apple Health recovery/nutrition data.

This app is for personal use first. Avoid overbuilding.

## Primary Product Goals

Build an app that helps answer:

- Did I train consistently this week?
- Am I progressing on my lifts?
- What should I lift next time?
- Am I recovering well enough to push hard?
- Am I hitting basic nutrition and sleep targets?

## Product Direction

This app should combine a Hevy-style lifting tracker with a health/recovery dashboard.

The app is meant to help users cut, bulk, or maintain without overthinking. It should use workout history, body weight trends, nutrition totals, sleep, steps, and recovery signals to give simple guidance.

The app should not become a food logging app. Nutrition should be imported from Apple Health when HealthKit is implemented.

The main value is not just storing workouts. The main value is answering:

- Am I on track?
- Should I push today?
- Am I recovering?
- Am I progressing?
- Do I need to adjust calories, steps, protein, or training?

Use simple explainable logic before adding anything AI-based.

## MVP Scope

Prioritize these features first:

1. Create and manage exercises.
2. Create custom training splits.
3. Log workouts manually.
4. Add sets with weight, reps, and optional RPE.
5. Save workout history locally.
6. Show basic progress for each exercise.
7. Suggest progressive overload using simple rules.
8. Prepare for future HealthKit integration.

Do not build these yet:

- Social feed
- Friends/followers
- Public profiles
- Subscription/paywall
- AI chat coach
- Backend/cloud sync
- Food logging
- App Store polish

## Tech Stack

Use:

- SwiftUI for UI
- SwiftData for local persistence
- MVVM architecture
- Swift Charts when needed
- HealthKit later
- iOS 17+

Avoid:

- UIKit unless necessary
- Firebase
- Supabase
- Backend services
- Complex dependency injection frameworks
- Premature abstractions

## Architecture Rules

Use this structure:

```txt
LiftOS/
  App/
  Models/
  Views/
  ViewModels/
  Services/
  Utilities/
  Docs/
```

Models should stay simple and persistence-friendly.

ViewModels should contain screen logic.

Services should handle external integrations, such as HealthKit.

Views should stay mostly declarative and should not contain heavy business logic.

## Data Model Priorities

Core models:

- Exercise
- WorkoutSession
- WorkoutExercise
- WorkoutSet
- TrainingSplit
- SplitDay
- ProgressionSuggestion
- HealthMetricSnapshot later

Each workout should store historical data permanently. Do not overwrite old workout data when exercise names or split names change later.

## Progressive Overload Rules

Start with simple double progression:

- Each exercise can have a target rep range.
- Example: 3 sets of 6-10 reps.
- If all working sets hit the top of the rep range, suggest increasing weight next time.
- If performance is below target, suggest repeating the same weight.
- If performance drops for multiple sessions, suggest reducing weight or volume.

Keep these rules explainable. Do not use black-box AI logic for MVP.

## HealthKit Plan

HealthKit is a future integration.

Create a placeholder HealthKitService with clear TODO comments for:

- Sleep duration
- Steps
- Active energy
- Body weight
- Resting heart rate
- Dietary calories
- Protein
- Carbs
- Fat

Do not request HealthKit permissions until the app has the workout logger working.

## Coding Style

Write clear Swift code.

Prefer readable names over clever abstractions.

Add comments only where they explain why something exists.

Do not create massive files.

Keep each screen focused.

After implementing changes, check that the app still builds.

## UX Rules

The app should feel simple and fast.

Main tabs:

- Home
- Workout
- Fitness
- Profile

Settings should be reachable from Profile instead of being a main tab.

Avoid clutter.

Use plain language:

- "Start Workout"
- "Add Set"
- "Save Workout"
- "Suggested Next Time"
- "Repeat Weight"
- "Increase Weight"

## Current Development Priority

The first priority is to create a working local workout tracker.

The second priority is progressive overload.

The third priority is HealthKit integration.

Do not skip ahead.
