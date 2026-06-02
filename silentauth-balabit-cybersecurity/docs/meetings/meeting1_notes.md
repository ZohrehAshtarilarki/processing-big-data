# Meeting 1 Notes: Stakeholder Alignment
Date/Start Time: <2026-02-27 13:00>
Date/End Time: <2026-02-27 15:00>
Facilitator: MLK Jr Library
Attendees: Ayush Mahajan, Zohreh Ashtarilarki, Minh Tran, Duy Do, Anthony Shmidt (on Group Discord call)

Decisions made

- Stakeholder persona: Security lead, strict requirements, cares more about false negatives than false positives, only a few users would be using this system

- Decision question:
- “Given just the raw data without processing, would frequencies and proportions between session characteristics be sufficient to distinguish between legal and illegal users?”

- Success criteria:
- SC1: Per evidence artifact, there is a significant difference in frequencies and proportions in the raw data determined by a heuristically defined bound
- SC2: The raw data is clean enough to use without additional processing; trust checks and assumption checks succeed
- SC3: A majority of evidence artifacts pass the given bound

- Scope exclusions:
- Not doing: We are not modifying the data to get additional columns (velocity, acceleration, etc.)
- Not doing: We are not determining how to distinguish between legal and illegal users
- Not doing: We are not incorporating training data to test if our results can be plausibly used

Open questions
- Q1: Is our decision question meaningful/realistic enough for the project requirements?
- Q2: What threshold would define acceptable alert volume for our stakeholder and how should we choose a heuristic duration threshold (data-driven vs. arbitrary).

Evidence plan (draft)
- Decision-driving artifacts:
- Trend slice of rows of mouse movements
- Histogram of mouse button activity
- Cohort comparison - session duration comparison of legal and illegal 
- Trust check:
	- x, y positive, timestamp positive
- Assumption test:
	- states and click types are distinct 

Action items (summary)
- PM: Create and split tasks on PM Board & Linear (Due: <03/01/26>)
- PM: Push meeting 1 artifacts as soon as possible. (Due: <03/03/26>)
- Data Engineers: Get started with doing their assigned work, meet again early next week (<Due: <03/05/26>)
- DST: TBD
