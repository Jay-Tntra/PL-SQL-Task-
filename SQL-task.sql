CREATE TABLE Students (
    student_id NUMBER PRIMARY KEY,
    student_name VARCHAR2(50),
    course VARCHAR2(30)
);

CREATE TABLE Marks (
    student_id NUMBER REFERENCES Students(student_id),
    subject VARCHAR2(30),
    score NUMBER
);

CREATE OR REPLACE FUNCTION get_student_total(p_student_id IN NUMBER)
RETURN NUMBER
IS
   v_total NUMBER;
BEGIN
   SELECT NVL(SUM(score), 0)
   INTO v_total
   FROM Marks
   WHERE student_id = p_student_id;

   RETURN v_total;
END;
/

CREATE OR REPLACE FUNCTION get_student_avg(p_student_id IN NUMBER)
RETURN NUMBER
IS
    v_avg NUMBER;
BEGIN
    SELECT NVL(AVG(score), 0)
    INTO v_avg
    FROM Marks
    WHERE student_id = p_student_id;

    RETURN v_avg;
END;
/

CREATE OR REPLACE FUNCTION get_grade(p_student_id IN NUMBER)
RETURN VARCHAR2
IS
    v_avg NUMBER;
    v_grade VARCHAR2(2);
BEGIN
    v_avg := get_student_avg(p_student_id);

    IF v_avg >= 90 THEN
        v_grade := 'A+';
    ELSIF v_avg >= 80 THEN
        v_grade := 'A';
    ELSIF v_avg >= 70 THEN
        v_grade := 'B';
    ELSIF v_avg >= 60 THEN
        v_grade := 'C';
    ELSE
        v_grade := 'F';
    END IF;

    RETURN v_grade;
END;
/


CREATE OR REPLACE FUNCTION course_topper(p_course IN VARCHAR2)
RETURN VARCHAR2
IS
    v_name Students.student_name%TYPE;
BEGIN
    SELECT s.student_name
    INTO v_name
    FROM Students s
    JOIN (
        SELECT student_id, SUM(score) AS total_marks
        FROM Marks
        GROUP BY student_id
    ) m ON s.student_id = m.student_id
    WHERE s.course = p_course
    ORDER BY m.total_marks DESC
    FETCH FIRST 1 ROWS ONLY;

    RETURN v_name;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'N/A';
END;
/

SELECT student_id, student_name,
       get_student_total(student_id) AS total_marks,
       get_student_avg(student_id) AS avg_marks,
       get_grade(student_id) AS grade
FROM Students;

SELECT course_topper('BCA') AS topper FROM dual;
/
