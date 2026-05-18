# Data Model

## Exercise

Represents a lift or movement.

Fields:

- id
- name
- category
- muscleGroup
- defaultRepMin
- defaultRepMax
- createdAt

Examples:

- Bench Press
- Squat
- Deadlift
- Lat Pulldown
- Pull-Up

## TrainingSplit

Represents a user-created routine.

Fields:

- id
- name
- days
- createdAt
- isActive

Example:

Push/Pull/Legs

## SplitDay

Represents one day inside a split.

Fields:

- id
- name
- orderIndex
- plannedExercises

Examples:

- Push
- Pull
- Legs
- Upper
- Lower

## WorkoutSession

Represents a completed workout.

Fields:

- id
- title
- date
- duration
- exercises
- notes

## WorkoutExercise

Represents one exercise inside a workout.

Fields:

- id
- exerciseNameSnapshot
- sets
- orderIndex

Use name snapshots so old workouts still make sense if an exercise is renamed later.

## WorkoutSet

Represents one set.

Fields:

- id
- setNumber
- weight
- reps
- rpe
- isWarmup
- completedAt

## ProgressionSuggestion

Not necessarily persisted at first.

Fields:

- exerciseName
- recommendationType
- suggestedWeight
- suggestedRepTarget
- explanation

Recommendation types:

- increaseWeight
- repeatWeight
- addReps
- deload
- insufficientData
