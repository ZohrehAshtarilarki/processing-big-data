# Meeting 1: Stakeholder Alignment
Team: SilentAuth (Sec 03, Team 01)
Date/Start Time: <2026-02-27 13:30>
Date/End Time: <2026-02-27 15:00>
Duration: 90 minutes
Facilitator (PM): Anthony Shmidt
Notetaker: Duy Do

Goal of the meeting:
Align on one stakeholder persona, one decision question, sprint scope, and assigned action items.

1) Quick round (5 min)
- Each person: one sentence on what the stakeholder needs from this dataset.

Ayush - “I think this dataset is very useful for authentication. If a user’s mouse movement patterns can be used to identify them, when used in collaboration with other authentication, it could significantly boost the security of a platform.”

Zohreh - “The stakeholder needs insight from this dataset to decide if behavioral monitoring can support early fraud or intrusion detection.”

Duy - “The stakeholder needs to see if there is any specific user that has suspicious mouse behavior compared to their historical data.”

Anthony - “The stakeholder could be interested in our dataset to identify how many commands per second or seconds per command a user is performing.”

Minh - “The stakeholder would need to be more concerned about Type II versus Type I errors/misauthentication as this method would produce several false positives.”

2) Stakeholder persona (10 min)

Who are they (role and context)?
The stakeholder is the security operations lead who requires additional security (on top of what they have; they work for an organization that requires extremely stringent security measures with only a few authorized users.
What do they care about (top 3 priorities)?
They care about being given accurate information about the user’s mouse movement patterns
Identifying unique users
Detecting suspicious activity based on a user’s mouse movements, such as significant changes in mouse movement behaviors.
What constraints do they have (time, budget, risk tolerance)?
Risk tolerance is one constraint. They will require accurate data.

Decision: TBD based on the results of our evidence

3) Decision question (10 to 15 min)

Draft 2 to 3 candidate decision questions and select one.

“Based on session-level behavior, should we deploy a rule-based mouse-dynamics risk score as a first detection layer, and what threshold would keep alerts manageable?”
Too broad
Hard to answer without processing data
“Given just the raw data without processing, would frequencies and proportions between session characteristics be sufficient to distinguish between legal and illegal users?”
Trend slice of rows of mouse movements based on session timestamp(movement being if the mouse was interacted with at all)
Histogram mouse button and state
Cohort comparison - session duration comparison of legal and illegal (heuristic threshold)
Trust check - x, y positive, timestamp positive
Assumption test - states and click types are distinct 

Checklist:
- Answerable with our data
- Relevant to a real decision
- Supportable with 3 to 5 evidence artifacts within 2 weeks

Final decision question (one sentence):
“Given just the raw data without processing, would frequencies and proportions between session characteristics be sufficient to distinguish between legal and illegal users?”

4) Success criteria (5 min)
- SC1: Per evidence artifact, there is a significant difference in frequencies and proportions in the raw data determined by a heuristically defined bound
- SC2: The raw data is clean enough to use without additional processing; trust checks and assumption checks succeed
- SC3: A majority of evidence artifacts pass the given bound

5) Scope exclusions (5 min)

What we will not do this sprint:
- Not doing: We are not modifying the data to get additional columns (velocity, acceleration, etc.)
- Not doing: We are not determining how to distinguish between legal and illegal users
- Not doing: We are not incorporating training data to test if our results can be plausibly used

6) Evidence brainstorm (10 min)

Candidate evidence artifacts:
- Artifact 1: Trend slice of rows of mouse movements based on session timestamp(movement being if the mouse was interacted with at all), comparing legal and illegal
- Artifact 2: Histogram of mouse button and state comparing legal and illegal
- Artifact 3: Cohort comparison - session duration comparison of legal and illegal 
- Trust check: Trust check - x, y positive, timestamp positive
- Assumption test: states and click types are distinct 

7) Risks and limitations (5 to 10 min)

Finalize 3 to 5 bullets. Make them specific.
There is an insufficient number of characteristics to compare and test; we will mitigate this in the future by extrapolating more columns (velocity, acceleration, etc.), but this issue can’t be handled with the current tools
There are too many states and mouse button possibilities to compare; we mitigate by switching from histogram to Top-N if this occurs.
Legal and illegal user data gets mixed; we mitigate by explicitly using the flag column in every step and by running scripts several times.
Our heuristic values are not substantial enough to obtain significant results; we mitigate by prioritizing Type II errors (i.e. requiring minimal difference) to match the Stakeholder’s goal of strict security.

8) Action items (10 min)
- List tasks with owners and due dates (these become sprint board tickets).

9) Wrap (2 min)

Confirm stakeholder persona, decision question, and next steps.

Stakeholder persona: Security lead, strict requirements, cares more about false negatives than false positives, only a few users would be using this system
Decision Question: 
“Given just the raw data without processing, would frequencies and proportions between session characteristics be sufficient to distinguish between legal and illegal users?”

Next steps:
- Update the global dataset to incorporate legal and illegal flags
- Meet with the prof on Tuesday, 3/3/26, to ensure valid sprint goals
- Tickets assigned and finished by Sun 3/1/26
- Finish Evidence Artifacts 1-3 by Thurs 3/5/26

