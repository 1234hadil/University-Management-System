# Project completion checklist

Status updated: 15 December 2026.

## Completed and validated
- [x] PostgreSQL relational schema, constraints, sample data, advanced SQL features, roles, and RLS.
- [x] Neo4j graph model, constraints, nodes, relationships, and six Cypher queries.
- [x] PostgreSQL performance experiment with 100,000 baseline events.
- [x] Three representative queries run with `EXPLAIN (ANALYZE, BUFFERS)` before and after indexing.
- [x] B-tree index on `event_date`, GIN index on `tags`, and composite B-tree index on `(student_id, academic_year, event_date DESC)`.
- [x] Before/after execution-time table and index trade-off discussion documented in `report/final_report.md`.
- [x] Independent clean-environment rebuilds documented for PostgreSQL 18.6 and Neo4j 5.
- [x] Optional PostgreSQL scale-up experiment reached 501.58 MB with 930,000 synthetic event rows; this is separate from the 100,000-row benchmark.
- [x] 12-slide presentation outline and Markdown report are present in the repository.
- [x] PostgreSQL ER diagram and screenshot evidence are present in the repository.

## Pending before final submission
- [ ] Optional Citus bonus: requires the instructor/course-provided Citus Docker Compose configuration. No Compose/Citus configuration is currently present in this repository, so no distributed benchmark is claimed.
- [ ] Generate and review the final PDF report; confirm it is 8–15 pages and all required sections render correctly.
- [ ] Generate and review the final 10–15-slide PowerPoint file.
- [ ] Add the reviewed final PDF and PowerPoint binaries to the repository.
- [ ] Run the instructor's exact clean-start commands from the supplied course environment and record the result.
- [ ] Confirm individual-work permission with the instructor, only if required by the course specification.

## Performance notes
The required performance baseline is the 100,000-row `enrollment_events` experiment. The separate scale-up script appends synthetic audit/event rows and reached 930,000 total rows and a 501.58 MB database in the recorded test. These datasets and measurements must not be mixed.

## Reproducibility limitation
The repository contains SQL and Cypher scripts but does not currently contain a Docker Compose deployment configuration. Environment setup is therefore manual until the official course Compose file is added.

## Submission note
Do not mark the Citus bonus or the final binary deliverables as complete until the Citus comparison has been executed (if the bonus is attempted) and the final PDF/PPTX files have been reviewed and committed.
