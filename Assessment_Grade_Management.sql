SET SERVEROUTPUT ON;

-- Assessment and Grade Management

-- Sequences
CREATE SEQUENCE ASSESSMENT_ID_SEQ
START WITH 2
INCREMENT BY 1;

CREATE SEQUENCE CLASS_ASSESSMENT_ID_SEQ
START WITH 1
INCREMENT BY 1;

-- Converts numeric grades into letter grades
CREATE OR REPLACE FUNCTION convert_grade(p_grade NUMBER)
RETURN VARCHAR2
IS
BEGIN
    IF p_grade >= 90 THEN
        RETURN 'A';
    ELSIF p_grade >= 80 THEN
        RETURN 'B';
    ELSIF p_grade >= 70 THEN
        RETURN 'C';
    ELSIF p_grade >= 60 THEN
        RETURN 'D';
    ELSE
        RETURN 'F';
    END IF;
END;
/

-- Insert a new assignment into the Assessment table.
CREATE OR REPLACE PROCEDURE create_assignment(p_description VARCHAR2)
IS 
BEGIN
    INSERT INTO ASSESSMENTS (ASSESSMENT_ID, DESCRIPTION)
    VALUES (ASSESSMENT_ID_SEQ.NEXTVAL, p_description);
    
    COMMIT;
END;
/

-- Records a student's grade for a specific assignment
CREATE OR REPLACE PROCEDURE enter_student_grade(
    p_class_id NUMBER,
    p_stu_id NUMBER,
    p_assessment_id NUMBER,
    p_numeric_grade NUMBER
)
IS
    v_student_count NUMBER;
    v_class_count NUMBER;
    v_assessment_count NUMBER;
BEGIN
    -- Check if student exists
    SELECT COUNT(*)
    INTO v_student_count
    FROM STUDENTS
    WHERE STU_ID = p_stu_id;
    
    IF v_student_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Student does not exist');
    END IF;
    
    -- Check if class exists
    SELECT COUNT(*)
    INTO v_class_count
    FROM CLASSES
    WHERE CLASS_ID = p_class_id;

    IF v_class_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20002, 'Class does not exist');
    END IF;

     -- Check if assignment exists
    SELECT COUNT(*)
    INTO v_assessment_count
    FROM ASSESSMENTS
    WHERE ASSESSMENT_ID = p_assessment_id;

    IF v_assessment_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20003, 'Assessment does not exist');
    END IF;
    
    -- Insert grade
    INSERT INTO CLASS_ASSESSMENTS (
        CLASS_ASSESSMENT_ID,
        DATE_TURNED_IN,
        NUMERIC_GRADE,
        LETTER_GRADE,
        COMMENTS,
        CLASS_ID,
        STU_ID,
        ASSESSMENT_ID
    )
    VALUES (
        CLASS_ASSESSMENT_ID_SEQ.NEXTVAL,
        SYSDATE,
        p_numeric_grade,
        convert_grade(p_numeric_grade),
        NULL,
        p_class_id,
        p_stu_id,
        p_assessment_id
    );
    
    COMMIT;
END;
/

-- VALID TEST CASES
-- Create a new assignment 
BEGIN
    create_assignment('Assignment 1');
END;
/

-- Valid student grade
BEGIN
    enter_student_grade(1, 101, 1, 85);
END;
/

-- Valid student grade with a different letter grade
BEGIN
    enter_student_grade(1, 101, 1, 74);
END;
/

SELECT * FROM ASSESSMENTS;
SELECT * FROM CLASS_ASSESSMENTS;

-- ERROR TEST CASES
-- Student does not exist
BEGIN
    enter_student_grade(1, 99999, 1, 85);
END;
/

-- Class does not exist
BEGIN
    enter_student_grade(99999, 101, 1, 85);
END;
/

-- Assessment does not exist
BEGIN
    enter_student_grade(1, 101, 99999, 85);
END;
/