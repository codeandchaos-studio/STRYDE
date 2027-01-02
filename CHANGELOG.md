# Changelog

All notable releases of STRYDE are documented here in plain, clear notes.

## 1.3.0 (Accurate Nutrition Math, Diet Filter & Timeline Safety Caps)

- Fixed high-weight calorie bug using Mifflin-St Jeor BMR with clean experience multipliers (Beginner 1.3, Intermediate 1.45, Advanced 1.6) and timeline-aware deficits across 1, 3, 6, 9, and 12 months.
- Added safe calorie caps and floors (Fat Loss max deficit -900/-950/-1,000 kcal, floor 1,500 kcal Male / 1,200 kcal Female; Body Gaining max surplus +300/+400/+500 kcal).
- Added the Aggressive Timeline warning badge on Setup, Today, and Progress whenever a timeline hits the safe cap.
- Fixed protein math to anchor to goal weight (with a healthy BMI 18.5 guard) instead of raw excess body weight (e.g., 130 kg to 90 kg now recommends 144 to 162g protein instead of 286g).
- Fixed water math to 30 ml per kg with safe bounds (2.0 L minimum, 4.0 L max, 4.5 L for Advanced).
- Added Vegetarian, Eggetarian, and Non-Veg diet preference across Setup and Settings so Chicken and fish are hidden for Vegetarian and Eggetarian users.
- Updated daily meal guides to a realistic 30% Morning / 40% Afternoon / 30% Evening split with food portions matching actual protein grams.
- Updated goal mode labels to Fat Loss, Lean Body, General Workout, and Body Gaining while preserving all existing saved user profiles.
- Auto-recalculates calories, protein, water, and steps after every weight check-in.

## 1.2.0 (Personalized Targets, Morning-First Flow, Body Report & Home Widget)

- Personalized offline target calculator on Setup Step 4 using age, height, sex, weight, goal, level, and weekly days to calculate daily Morning Steps, Calorie Range (lower to upper limit), Protein Range (min to max), Daily Water (L and ml), and Morning Pre-Meal Water.
- Auto-calculated, locked Sets and Reps inside every guided workout slide based on your profile and training week.
- New mandatory morning-first guided flow order: Morning Steps first, Morning Pre-Meal Water before eating, Morning Meal, Exercises, Cool-Down dial (no free skip button inside the flow), Remaining Meals, Daily Hydration, and Feel Check-In.
- Honest accountability reminder modal if you try to skip mandatory steps, water, meals, or exercises.
- Quick-add shortcuts right below the 3 Home cards so you can log Calories, Protein, and Water (+250 ml / +500 ml) without opening Nutrition.
- Rebuilt Nutrition & Food screen with a liquid Water Tank gauge, morning water marker, and range-aware Calorie and Protein bars while preserving all existing data.
- Rebuilt Progress screen (Day, Week, Month views with your daily targets) and Body & Check-In screen (bottom nav bar hidden, goal-tailored measurements, Sunday weekly Front/Back/Side photos, and Monthly Journey Report with a sidebar dot when ready).
- Added native Android Sunday Body Check-In reminder notifications that fire even when the app is closed.
- Added the flagship STRYDE Daily Command 4x2 offline Android home screen widget with Day progress, Steps, Calories, Protein, Water, one-tap +250 ml water logging, and Start/Resume Day shortcut.
- Schema-safe local storage keeps all existing logs, meals, measurements, streaks, and photos intact across updates.

## 1.1.0 (Guided Workout Flow & Smoother Experience)

- New step-by-step guided workout flow: tap Start Day to move smoothly through meals, exercises, cool-downs, and water checks without returning to the list.
- Automatic Start and Peak motion loop on exercise slides, with tap-to-pause and clear frame buttons.
- Two-step Finish and Next buttons inside each exercise slide, plus smooth Sets and Reps counters with zero screen flicker.
- Clean fullscreen circular cool-down dial with calming tips and an Up Next reminder during the last 10 seconds.
- Easy, Good, or Hard session feel check-in at the end of each workout, saved to your History.
- Cleaner Day Training screen: prominent Start Day card with a short guide note, and a collapsible dropdown for the exercise list instead of manual checkboxes.
- Removed the loading bar from the launch screen so only the crest animation, name, and tagline appear.
- Smoother scrolling, dropdown animations, and faster image loading across the app.

## 1.0.0 (Initial Android Release)

- 3-second vector launch animation and 4-step setup capturing name, birth date, body measurements, goal, experience level, program length (1 month to 1 year), start date, and preferred workout time.
- One-time Welcome summary with daily calorie, protein, and water goals.
- Researched weekly workout plans: 3-week cardio and foundational start for beginners, followed by Chest, Back, Legs, Shoulders, Glutes, Cardio, and Rest & Flexible Meal days. Intermediate and Advanced splits include automatic recovery weeks every 4th week.
- Daily training checklists starting with 7 exercises, sets and reps counters before each toggle, configurable cool-down timers (1 to 10 minutes in Settings, default 5 minutes), and a More Exercises (+3) button for extra related work.
- Full English library with 708 built-in exercises, muscle and equipment filters, illustrations, and clear step-by-step instructions.
- All-day nutrition tracking with Morning, Afternoon, and Evening protein targets, meal note logging, staple food browser, favorite homemade dishes, portion steppers, and water intake controls.
- Progress tracking with Day and Week views, real calendar countdowns, weekly weight check-ins, Month 1 milestone comparison, Skip Today schedule shift, Streak Shield with safer exercise swaps, warm-up set builder, plate loader, and 1RM calculator.
- Editable profile details and custom cover/profile photos stored only on the device.
- Daily summary reminder at your chosen time with a direct End Day button.
- In-app update check and installation from official GitHub releases.
