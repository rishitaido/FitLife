# HealthKit Plan

HealthKit is a future integration. Do not request permissions until the workout logger and basic dashboard are working.

## Data To Read Later

- Dietary calories.
- Protein.
- Carbs.
- Fat.
- Body weight.
- Sleep duration.
- Steps.
- Active energy.
- Resting heart rate.
- HRV, if available.
- Workouts, if useful.

## Nutrition Direction

LiftOS should not become a food logging app. The user already tracks food elsewhere, and nutrition totals should come from Apple Health once permissions are implemented.

## Version 0.1

- Keep `HealthKitService` as a placeholder.
- Show HealthKit data as placeholder dashboard values until permissions are implemented.
- Do not request HealthKit permissions.

## Version 0.3

- Add HealthKit read permissions.
- Import daily nutrition totals, steps, sleep, and body weight.
- Normalize data into dashboard-friendly snapshots.

## Design Principles

- Read only what the app needs.
- Keep permissions explainable.
- Keep HealthKit code inside services.
- Keep dashboard and coaching logic independent from raw HealthKit queries.
