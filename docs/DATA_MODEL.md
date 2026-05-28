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
- totalVolume
- totalSets
- prCount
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

## UserGoal

Represents the user's current cut, bulk, or maintenance target.

Fields:

- id
- goalType
- calorieTarget
- proteinTarget
- stepTarget
- sleepTarget
- weeklyWeightRateTarget

## DailyHealthSnapshot

Represents one day of health and nutrition data. Apple Health should populate this later.

Fields:

- id
- date
- strainScore
- recoveryScore
- sleepScore
- calories
- protein
- carbs
- fat
- steps
- activeEnergy
- restingHeartRate
- hrv
- respiratoryRate
- spo2
- bodyTemperature
- bodyWeight

## TimelineEvent

Represents an item in the Home daily feed.

Fields:

- id
- date
- type
- title
- subtitle
- value

Event types:

- sleep
- strengthWorkout
- cardio
- nutrition
- weighIn
- recovery

## Routine

Represents a simple saved workout routine.

Fields:

- id
- name
- exercises
- createdAt
