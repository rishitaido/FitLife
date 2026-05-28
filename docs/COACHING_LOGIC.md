# Coaching Logic

Coaching should be simple, explainable, and goal-based before anything AI-driven is added.

## Goal Types

- Cut: lose about 0.5-1.0 lb per week.
- Bulk: gain about 0.25-0.5 lb per week.
- Maintain: keep body weight stable while progressing training.

## Daily Inputs

Future coaching should use:

- Current goal.
- Calories from Apple Health.
- Protein from Apple Health.
- Sleep duration.
- Steps.
- Active calories.
- Body weight trend.
- Last workout.
- Weekly workout target.

## Example Messages

- You are on track for your cut. Protein is low, but sleep and steps are good.
- Weight is up today, but the 7-day average is stable. Do not overcorrect.
- Recovery looks poor. Train, but keep volume moderate.
- You hit calories and protein 5 of the last 7 days. Stay consistent.

## Initial Rules

- Prefer 7-day body weight averages over single weigh-ins.
- Avoid recommending calorie changes from one noisy day.
- If protein is below target, suggest fixing protein before changing calories.
- If sleep and recovery are poor, suggest moderating volume instead of skipping automatically.
- If all working sets hit the top of the target rep range, suggest increasing weight next time.
- If performance is below target, suggest repeating the same weight.
- If performance drops across multiple sessions, suggest reducing load or volume.

## MVP Boundary

For now, show placeholders and keep decisions local. Do not add AI coaching, backend scoring, or manual food input.
