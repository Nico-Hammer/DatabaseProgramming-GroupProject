-- 4.2 Academic Reporting Module

-- 1. The Package Specifications
CREATE OR REPLACE PACKAGE academic_reporting_pkg AS
    -- Procedure for showing enrollments with no final grade
    PROCEDURE show_missing_grades(
        p_start_date IN DATE DEFAULT NULL,
        p_end_date IN DATE DEFAULT NULL
        );
        
    -- Procedure to show details of classes offered in a date range 
    PROCEDURE show_class_offerings(
        p_start_date IN DATE,
        p_end_date IN DATE
        );
        
    -- Public function for counting classes for a specific course
    FUNCTION count_classes_per_course(p_course_id IN NUMBER)
    RETURN NUMBER;
END academic_reporting_pkg;
/

SET SERVEROUTPUT ON;
-- 2. The Package Body
CREATE OR REPLACE PACKAGE BODY academic_reporting_pkg AS

    -- Private Function: compute_average_grade
    FUNCTION compute_average_grade(p_class_id IN NUMBER) RETURN NUMBER IS 
        v_avg_grade NUMBER;
    BEGIN
        SELECT AVG(numeric_grade)
        INTO v_avg_grade
        FROM class_assessments
        WHERE class_id = p_class_id;
        
        RETURN NVL(v_avg_grade, 0);
    END compute_average_grade;
    
    -- Procedure: show_missing_grades
    PROCEDURE show_missing_grades(p_start_date IN DATE DEFAULT NULL, p_end_date IN DATE DEFAULT NULL) 
    IS
        v_start DATE;
        v_end DATE;
    BEGIN
        IF p_start_date IS NOT NULL AND p_end_date IS NOT NULL THEN
            v_start := p_start_date;
            v_end   := p_end_date;
        ELSIF p_start_date IS NULL AND p_end_date IS NULL THEN
            v_start := SYSDATE - 365;
            v_end   := SYSDATE;
        ELSIF p_start_date IS NOT NULL THEN
            v_start := p_start_date;
            v_end   := SYSDATE;
        ELSE
            v_start := p_end_date - 365;
            v_end   := p_end_date;
        END IF;

        DBMS_OUTPUT.PUT_LINE('--- MISSING GRADES REPORT ---');
        
        FOR rec IN (
            SELECT class_id, stu_id, status, enrollment_date
            FROM enrollments
            WHERE final_letter_grade IS NULL
            AND enrollment_date BETWEEN v_start AND v_end
            ORDER BY enrollment_date DESC
        ) LOOP
            DBMS_OUTPUT.PUT_LINE('Class: ' || rec.class_id || ' | Student: ' || rec.stu_id || ' | Status: ' || rec.status || ' | Date: ' || rec.enrollment_date);
        END LOOP;
    END show_missing_grades;
    
    -- Procedure: show_class_offerings
    PROCEDURE show_class_offerings(p_start_date IN DATE, p_end_date IN DATE)
    IS
    BEGIN
        DBMS_OUTPUT.PUT_LINE('--- CLASS OFFERINGS REPORT ---');

        FOR rec IN (
            SELECT DISTINCT
                   c.class_id,
                   c.start_date,
                   crs.title AS course_title,
                   crs.section_code AS section_code,
                   ins.first_name || ' ' || ins.last_name AS instructor_name
              FROM classes c
              JOIN enrollments e
                ON e.class_id = c.class_id
              JOIN courses crs
                ON c.course_id = crs.course_id
              JOIN sections sec
                ON crs.section_code = sec.section_code
              JOIN instructors ins
                ON c.instr_id = ins.instructor_id
             WHERE c.start_date BETWEEN p_start_date AND p_end_date
             ORDER BY c.start_date, c.class_id
        ) LOOP
            DBMS_OUTPUT.PUT_LINE(
                'CLASS_ID=' || rec.class_id ||
                ' | START_DATE=' || rec.start_date ||
                ' | COURSE_TITLE=' || rec.course_title ||
                ' | SECTION_CODE=' || rec.section_code ||
                ' | INSTRUCTOR_NAME=' || rec.instructor_name ||
                ' | AVERAGE_GRADE=' ||
                ROUND(compute_average_grade(rec.class_id), 2)
            );
        END LOOP;
    END show_class_offerings;
    
    -- Function: count_classes_per_course
    FUNCTION count_classes_per_course(p_course_id IN NUMBER)
    RETURN NUMBER IS
        v_count NUMBER;
    BEGIN
        SELECT COUNT(*)
        INTO v_count
        FROM classes
        WHERE course_id = p_course_id;
        
        RETURN v_count;
    END count_classes_per_course;
END academic_reporting_pkg;
/
    