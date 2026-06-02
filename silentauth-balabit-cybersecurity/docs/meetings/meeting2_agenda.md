# Meeting 2: Decision Review and Finalize Brief
Team: Silent Auth (Team 1)
Date/Start Time: <2026-03-09 20:45>
Date/End Time: <2026-03-09 21:45>
Duration: 45 to 60 minutes
Facilitator (PM): Anthony Shmidt
Notetaker: All Team Members

Goal of the meeting:
Review evidence artifacts, agree on a recommendation, and finalize the Decision Brief and Action Plan.

1) Status check (5 min)
- What artifacts are complete?
A1, Trust Check complete
- What is blocked?
A2: waiting on labels to be attached to the global dataset
A3: minor bug introduced, near completion
Assumption Check: waiting on labels to be attached to the global dataset

Ayush

2) Evidence walkthrough (20 to 25 min)
For each artifact:

A1:
- What does it show (one sentence)?
The difference in volume of mouse actions between legal and illegal users is insignificant (Manhattan distance < 1, 0.26).
- Why does it matter to the decision?
It shows the client that this metric (mouse actions) provides sufficient insight on user validity without further work.
- Any caveats?
N/A

A2:
- What does it show (one sentence)?
The difference in frequency between the mouse button and the mouse states of legal and illegal users is significant/insignificant (using Manhattan distance).
- Why does it matter to the decision?
It shows the client that this metric (mouse state/button frequencies) provides sufficient insight into user validity without further work.
- Any caveats?
N/A

A3:
- What does it show (one sentence)?
The difference between average session lengths of legal and illegal users is insignificant/significant (. 
- Why does it matter to the decision?
It shows the client that this metric (session length) provides sufficient insight into user validity without further work.
- Any caveats?
N/A

Trust:
- What does it show (one sentence)?
The x, y, and timestamp columns are devoid of invalid entries (negatives, non-numeric, etc.).
- Why does it matter to the decision?
It shows the client that the evidence artifacts dependent on those columns (A1, A3) are valid.
- Any caveats?
N/A

Assumption:
- What does it show (one sentence)?
The mouse states and mouse button fields were devoid of/contain abnormal/excessive values.
- Why does it matter to the decision?
It shows the client that the evidence artifacts dependent on those columns (A2) are valid.
- Any caveats?
N/A

Artifacts (naming conventions may change in final submission as needed):
- A1: out/evidence/legal_trend_histogram.txt
out/evidence/illegal_trend_histogram.txt
out/evidence/trend_manhattan_distance.txt
- A2: out/evidence/legal_state_histogram.txt
out/evidence/illegal_state_histogram.txt
out/evidence/state_manhattan_distance.txt
out/evidence/legal_button_histogram.txt
out/evidence/illegal_button_histogram.txt
out/evidence/button_manhattan_distance.txt
- A3: out/evidence/legal_session_length_histogram.txt
out/evidence/illegal_session_length_histogram.txt
- Trust check: out/evidence/trust_check_report.txt
- Assumption test: out/evidence/assumption_test_value_domains.txt

3) Recommendation drafting (10 to 15 min)
Draft 1 to 3 recommendation bullets and verify they are supported by evidence.
The current dataset is/isn’t clean and full enough as is to be used without further investment in processing/cleaning (depending on whether ⅔ evidence heuristics pass)

4) Action plan finalization (10 min)
Confirm owners, due dates, and definitions of done for remaining deliverables.
Everyone continues working on the assigned tasks.
Due Date: 9:00 pm Tuesday, 10th March, 2026

Refer to the Linear or PM Board Google Sheet for details on remaining tasks.
Ayush: Finalize A2, A3
Minh: Create a new dataset with the needed columns
Zohreh: Wait for the new dataset, run the Assumption check for artifact

5) Wrap (2 min)
Confirm the plan, finalize the Decision Brief, and complete the remaining tasks.
Plan stays as is. We meet again on Wednesday night to finalize the submission.

