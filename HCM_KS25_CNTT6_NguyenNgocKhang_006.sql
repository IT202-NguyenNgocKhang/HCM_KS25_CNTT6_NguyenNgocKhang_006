CREATE DATABASE academic_management;
USE academic_management;
/* PHẦN 1 - DDL */
CREATE TABLE courses (
	course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(50) NOT NULL,
    course_code VARCHAR(10) NOT NULL UNIQUE,
    department VARCHAR(50) NOT NULL,
    creation_date DATE
);

CREATE TABLE students (
	student_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    major VARCHAR(100) NOT NULL,
    phone_number VARCHAR(15) NOT NULL UNIQUE,
    gpa DECIMAL(2,1) DEFAULT 4.0 CHECK(gpa BETWEEN 0.0 AND 4.0)
);

CREATE TABLE enrollments (
	enrollment_id INT PRIMARY KEY,
    course_id INT,
    student_id INT,
    enroll_time DATETIME NOT NULL,
    credits INT NOT NULL CHECK(credits > 0),
    `status` ENUM('Pending', 'Completed', 'Dropped'),
    FOREIGN KEY (course_id) REFERENCES courses(course_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

CREATE TABLE enrollment_details (
	detail_id INT PRIMARY KEY,
    enrollment_id INT,
    attendance_check VARCHAR(200) NOT NULL,
    detail_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

CREATE TABLE academic_logs (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    detail_id INT,
    student_id INT,
    log_time DATETIME NOT NULL,
    note TEXT,
    FOREIGN KEY (detail_id) REFERENCES enrollment_details(detail_id),
    FOREIGN KEY (student_id) REFERENCES students(student_id)
);

/* PHẦN 2 - DML */
-- CÂU 1 -- INSERT
-- BẢNG 1
INSERT INTO courses VALUES
(NULL, 'Lập trình Java', 'JAVA01', 'CNTT', '2023-12-03'),
(NULL, 'Cấu trúc dữ liệu', 'DSA02', 'Khoa học máy tính', '1996-11-25'),
(NULL, 'Cơ sở dữ liệu', 'SQL03', 'CNTT', '2001-07-08'),
(NULL, 'Mạng máy tính', 'NET04', 'Truyền thông', '1998-01-19'),
(NULL, 'Trí tuệ nhân tạo', 'AI05', 'Khoa học máy tính', '2000-09-30');

-- BẢNG 2
INSERT INTO students VALUES
(NULL, 'Nguyễn Văn Hải', 'Hệ thống TT', '0931112223', 3.8),
(NULL, 'Trần Thu Hà', 'Kỹ thuật PM', '0932223334', 4.0),
(NULL, 'Lê Quốc Tuấn', 'An toàn TT', '0933334445', 3.6),
(NULL, 'Phạm Minh Châu', 'Dữ liệu lớn', '0934445556', 3.9),
(NULL, 'Hoàng Gia Bảo', 'Kỹ thuật PM', '0935556667', 3.7);

-- BẢNG 3
INSERT INTO enrollments VALUES
(7001, 1, 1, '2024-05-20 08:00', 3, 'Pending'),
(7002, 2, 2, '2024-05-20 09:30', 4, 'Completed'),
(7003, 3, 3, '2024-05-20 10:15', 3, 'Pending'),
(7004, 4, 5, '2024-05-21 07:00', 3, 'Completed'),
(7005, 5, 4, '2024-05-20 08:45', 4, 'Dropped');

-- BẢNG 4
INSERT INTO enrollment_details VALUES 
(8001, 7002, 'Đủ điều kiện thi', '2024-05-20 10:00'),
(8002, 7004, 'Vắng 1 buổi', '2024-05-21 08:00'),
(8003, 7001, 'Đang học', '2024-05-20 09:00'),
(8004, 7003, 'Nghỉ phép', '2024-05-20 11:00'),
(8005, 7005, 'Không đi học', '2024-05-21 09:00');

INSERT INTO academic_logs VALUES
(NULL, 8003, 1, '2024-05-20 09:05', 'Bắt đầu lớp học'),
(NULL, 8001, 2, '2024-05-20 10:05', 'Hoàn tất môn học'),
(NULL, 8004, 3, '2024-05-20 11:10', 'Đang sắp xếp lịch bù'),
(NULL, 8002, 5, '2024-05-21 08:10', 'Chờ phê duyệt điểm'),
(NULL, 8005, 4, '2024-05-21 09:05', 'Hủy do vắng quá số buổi');

-- CÂU 2 - UPDATE & DELETE
-- 1. UPDATE
SET SQL_SAFE_UPDATES = 0;
UPDATE enrollments e
INNER JOIN courses c ON e.course_id = c.course_id
SET e.credits = e.credits + 1
WHERE e.`status` = 'Completed' AND YEAR(c.creation_date) < 2000;

-- 2. DELETE
DELETE FROM academic_logs WHERE DATE(log_time) < '2024-05-20';

/* PHẦN 3 - TRUY VẤN CƠ BẢN */
-- CÂU 1 
SELECT full_name, major, gpa
FROM students
WHERE gpa > 3.8 OR major = 'Kỹ thuật PM';

-- CÂU 2
SELECT course_name, course_code
FROM courses
WHERE (creation_date BETWEEN '1998-01-01' AND '2001-12-31') AND (course_id LIKE 'A%');

-- CÂU 3
SELECT enrollment_id, enroll_time, credits
FROM enrollments
ORDER BY credits DESC
LIMIT 2
OFFSET 2;

/* PHẦN 4 - TRUY VẤN NÂNG CAO */
-- CÂU 1
SELECT c.course_name, s.full_name, s.major, e.credits, e.enroll_time
FROM enrollments e
INNER JOIN courses c ON e.course_id = c.course_id
INNER JOIN students s ON e.student_id = s.student_id;

-- CÂU 2
SELECT s.full_name, SUM(e.credits) AS total_credits
FROM students s
INNER JOIN enrollments e
WHERE e.`status` = 'Completed'
GROUP BY s.full_name
HAVING SUM(e.credits) > 120;

-- CÂU 3
SELECT student_id, full_name, gpa
FROM students
WHERE gpa IN (SELECT MAX(gpa) FROM students);

/* PHẦN 5 */
-- CÂU 1 - INDEX
CREATE INDEX idx_enrollments
ON enrollments(`status`, credits);

-- CÂU 2 - VIEW
CREATE VIEW view_student AS
SELECT s.full_name, COUNT(s.student_id) AS total_course, SUM(e.credits) AS total_credit
FROM students s
INNER JOIN enrollments e ON e.student_id = s.student_id
WHERE  e.`status` <> 'Dropped' 
GROUP BY s.full_name;

SELECT * FROM view_student;

/* PHẦN 6 */
-- CÂU 1
DELIMITER //
	CREATE TRIGGER trigger_after_update_enrollments
    AFTER UPDATE ON enrollments
    FOR EACH ROW
    BEGIN
		IF NEW.status = 'Completed' THEN
			INSERT INTO academic_logs VALUES
            (NULL, (SELECT ed.detail_id FROM enrollment_details ed WHERE ed.enrollment_id = NEW.enrollment_id), NEW.student_id, NOW(), 'Course completed');
		END IF;
    END //
DELIMITER ;

UPDATE enrollments
SET `status` = 'Completed'
WHERE enrollment_id = 7003;

-- CÂU 2
DELIMITER //
	CREATE TRIGGER trigger_after_insert_enrollments
    AFTER INSERT ON enrollments
    FOR EACH ROW
    BEGIN
		IF NEW.`status` = 'Completed' THEN
			UPDATE students s
            SET gpa = 
            CASE
				WHEN gpa + 0.1 > 4.0 THEN gpa = 4.0
				ELSE gpa + 0.1
			END 
			WHERE student_id = NEW.student_id;
		END IF;
    END //
DELIMITER ;

INSERT INTO enrollments VALUES
(7006, 5, 5, '2024-05-20 08:45', 4, 'Completed');

/* PHẦN 7 */
-- CÂU 1
DELIMITER //
	CREATE PROCEDURE pcd_check_credit (IN p_student_id INT, OUT p_message_text VARCHAR(100))
    BEGIN
		DECLARE total_credit INT;
		
		SELECT SUM(e.credits) INTO total_credit
		FROM enrollments e
		WHERE `status` = 'Completed' AND p_student_id = e.student_id
		GROUP BY p_student_id;
				
		IF (total_credit) > 100 THEN
			SET p_message_text = 'Excellent progress';
		ELSE IF (total_credit) = 100 THEN
			SET p_message_text = 'Target met';
		ELSE
			SET p_message_text = 'Normal progress';
		END IF;
        END IF;
    END //
DELIMITER ;
DROP PROCEDURE pcd_check_credit;

SET @msg = '';
CALL pcd_check_credit (5, @msg);
SELECT @msg;