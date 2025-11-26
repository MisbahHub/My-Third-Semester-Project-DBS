# University Research & Course Management System (URCMS)

## Project Overview
URCMS is a database system designed to manage academic and research activities at a university. It tracks:

- Departments, Faculty, and Students  
- Courses, Sections, and Enrollments  
- Research Projects, Project Members, and Publications  

The system ensures data is accurate, consistent, and easily retrievable.

## Features
- Normalized database structure (up to 3NF) to prevent redundancy  
- Relationships enforced via **primary keys, foreign keys, and constraints**  
- **Triggers** to automate validation (e.g., prevent over-enrollment)  
- **Stored procedures** to simplify common operations (e.g., adding publications)  
- **Views** to easily retrieve project members or academic data  

## Database Design Highlights
- **Separate Course & Section tables:** Sections store semester-specific info without duplicating course data  
- **Polymorphic ProjectMember table:** Single table supports both students and faculty in projects  
- **Constraints & Integrity Rules:** Enforce valid data ranges and maintain relationships  

## Getting Started
1. Run the provided **DDL script** to create all tables, indexes, triggers, procedures, and views.  
2. Insert sample data using the **sample data scripts**.  
3. Run SQL queries to explore enrollments, courses, projects, and publications.  

## Notes
- Unique constraints prevent duplicate entries for emails, course codes, etc.  
- ON DELETE CASCADE ensures related records are removed automatically.  
- Scalable design suitable for academic management and research tracking.
