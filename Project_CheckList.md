# Project completion checklist

Status updated for the submission on 2 December 2026.

## Completed
- [x] Review the PostgreSQL and Neo4j scripts against the available lab outputs.
- [x] Add institution, course, instructor, academic year, and author details to the project documentation.
- [x] Capture screenshots of PostgreSQL, Neo4j, and query/performance results.
- [x] Push the reviewed project files to the public GitHub repository.
- [x] Create and embed the PostgreSQL relationship diagram; use GitHub-compatible Mermaid flowchart syntax in `docs/er_diagram.md` and `report/final_report.md`.
- [x] Prepare the 12-slide PowerPoint deck locally.
- [x] Generate and upload the PDF submission edition of the report to `report/University_Management_System_Final_Report (1).pdf`.

## Still pending
- [x] Upload the final PDF report to `report/University_Management_System_Final_Report (1).pdf`.
- [x] Upload the PowerPoint presentation to `presentation/University_Management_System_Presentation (2).pptx`.
- [x] Verify all five PostgreSQL scripts from start to finish in a new isolated PostgreSQL 18.6 container and database (`ums-clean-test`): schema, seed data, advanced features, security roles/RLS policies, and 100,000-row performance test.
- [x] Verify all four Neo4j Cypher scripts from start to finish in a new isolated Neo4j 5 container (`ums-neo4j-clean-test`): 3 uniqueness constraints, 16 nodes, 19 relationships, and successful execution of the six query examples.
- [x] Complete independent clean-environment rebuilds for both PostgreSQL and Neo4j without modifying the original database containers.
- [ ] Confirm individual-work permission with the instructor, only if required by the course specification.

## Submission note

The repository includes the SQL and Cypher implementation, test evidence, README, Markdown report, ER diagram, final PDF report, and PowerPoint presentation. Independent clean-environment rebuilds for PostgreSQL and Neo4j were completed successfully on 2 December 2026.
