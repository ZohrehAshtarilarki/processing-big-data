# Meeting 2 Notes: Decision Review and Finalize Brief
Date/Start Time: <2026-03-09 20:45>
Facilitator: Anthony Shmidt
Attendees: Minh Tran, Zohreh Ashtarilarki, Duy Do, Ayush Mahajan

Evidence reviewed
- A1: trend slices of legal/illegal mouse actions over bins of 50 ms, compared via Manhattan distance
- A2: mouse button and mouse state histograms of legal/illegal users, compared via Manhattan distance
- A3: cohort compare session lengths of legal/illegal users, in progress
- Trust check: ensure x, y, record_timestamp, and client_timestamp fields are all positive and non-null
- Assumption test: ensure mouse button and state fields are distinct and limited

Final recommendation (draft)
- R1: If heuristics pass, further funding on resources and tools for data cleaning and processing would not be needed; the team can progress as is
- R2: If heuristics pass, further funding on resources and tools for data cleaning and processing would be needed; the team will need more data to progress
- R3 (optional): 

Final risks and limitations
- L1: No further processing/cleaning will be done this sprint; the necessity of which is what this sprint aims to determine
- L2: Invalid/malformed data fields could cause evidence pieces to become invalid; risks mitigated by running trust and assumption checks
- L3: Working with various files could cause corruption or inconsistent results due to human error; risk mitigated by collating all necessary fields into one shared file

Final action items
- Minh: Create new dataset (Due: 3/10/26) DoD: Collated dataset with user, session, and is_illegal fields added uploaded to IBM server
- Ayush: Finalize A2, A3 (Due: 3/11/26) DoD: Tested/functional scripts to generate legal/illegal mouse state, mouse button, and session length histograms; tested/functional scripts to compare them via cohort comparison; artifacts listed under A2 and A3 above
- Zohreh: Rerun Assumption check with new dataset (Due: 3/11/26) DoD: out/evidence/assumption_test_value_domains.txt generated with new dataset, no changes to script needed

