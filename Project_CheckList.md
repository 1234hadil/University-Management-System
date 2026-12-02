# Project completion checklist

Status updated for the submission on 2 December 2026.

## Completed
- [x] Review the PostgreSQL and Neo4j scripts against the available lab outputs.
- [x] Add institution, course, instructor, academic year, and author details to the project documentation.
- [x] Capture screenshots of PostgreSQL, Neo4j, and query/performance results.
- [x] Push the reviewed project files to the public GitHub repository.
- [x] Create and embed the PostgreSQL relationship diagram; use GitHub-compatible Mermaid flowchart syntax in `docs/er_diagram.md` and `report/final_report.md`.
- [x] Prepare the 12-slide PowerPoint deck locally.
- [x] Generate a PDF submission edition of the report. The PDF is available as a downloadable file in the ChatGPT conversation/library; it has not yet been committed to this repository.

## Still pending
- [ ] Upload `University_Management_System_Final_Report.pdf` to this GitHub repository.
- [ ] Upload `University_Management_System_Presentation.pptx` to this GitHub repository.
- [x] Verify all five PostgreSQL scripts from start to finish in a new isolated PostgreSQL 18.6 container and database (`ums-clean-test`): schema, seed data, advanced features, security roles/RLS policies, and 100,000-row performance test.
- [x] Verify all four Neo4j Cypher scripts from start to finish in a new isolated Neo4j 5 container (`ums-neo4j-clean-test`): 3 uniqueness constraints, 16 nodes, 19 relationships, and successful execution of the six query examples.
- [x] Complete independent clean-environment rebuilds for both PostgreSQL and Neo4j without modifying the original database containers.
- [ ] Confirm individual-work permission with the instructor, only if required by the course specification.

## Submission note

The repository includes the SQL and Cypher implementation, test evidence, README, Markdown report, and ER diagram. The PDF and PowerPoint files have been generated but are not yet in the repository. Independent clean-environment rebuilds for PostgreSQL and Neo4j were completed successfully on 2 December 2026. The generated PDF and PowerPoint are still pending repository upload. Do not describe pending items as completed.
