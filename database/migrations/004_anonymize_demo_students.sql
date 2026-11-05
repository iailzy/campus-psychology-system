USE campus_psychology;

UPDATE users
SET real_name = '演示学生', student_no = '2026001001'
WHERE username = 'student';

UPDATE users
SET real_name = '演示同学', student_no = '2026001002'
WHERE username = 'student2';
