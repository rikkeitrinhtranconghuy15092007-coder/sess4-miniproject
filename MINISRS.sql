------------------------------------------------------------------
-- PHẦN I: THIẾT KẾ & TẠO BẢNG (DDL)
------------------------------------------------------------------

-- 1. Tạo cơ sở dữ liệu
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'OnlineLearningDB')
BEGIN
    CREATE DATABASE OnlineLearningDB;
END
GO
USE OnlineLearningDB;
GO

-- Xóa bảng cũ nếu đã tồn tại để chạy lại từ đầu (theo thứ tự từ bảng con đến bảng cha)
DROP TABLE IF EXISTS Score;
DROP TABLE IF EXISTS Enrollment;
DROP TABLE IF EXISTS Course;
DROP TABLE IF EXISTS Instructor;
DROP TABLE IF EXISTS Student;
GO

-- 2. Tạo bảng Sinh viên
CREATE TABLE Student (
    StudentID INT PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    DateOfBirth DATE,
    Email VARCHAR(100) UNIQUE NOT NULL
);

-- 3. Tạo bảng Giảng viên
CREATE TABLE Instructor (
    InstructorID INT PRIMARY KEY,
    FullName NVARCHAR(100) NOT NULL,
    Email VARCHAR(100) NOT NULL
);

-- 4. Tạo bảng Khóa học
CREATE TABLE Course (
    CourseID INT PRIMARY KEY,
    CourseName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(255),
    NumSessions INT,
    InstructorID INT,
    FOREIGN KEY (InstructorID) REFERENCES Instructor(InstructorID)
);

-- 5. Tạo bảng Đăng ký học
CREATE TABLE Enrollment (
    StudentID INT,
    CourseID INT,
    EnrollDate DATE DEFAULT GETDATE(),
    PRIMARY KEY (StudentID, CourseID), -- Ràng buộc không cho đăng ký trùng khóa
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- 6. Tạo bảng Kết quả học tập
CREATE TABLE Score (
    StudentID INT,
    CourseID INT,
    MidtermScore DECIMAL(4,2) CHECK (MidtermScore >= 0 AND MidtermScore <= 10),
    FinalScore DECIMAL(4,2) CHECK (FinalScore >= 0 AND FinalScore <= 10),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID, CourseID) REFERENCES Enrollment(StudentID, CourseID)
);
GO

------------------------------------------------------------------
-- PHẦN II: NHẬP DỮ LIỆU BAN ĐẦU (DML)
------------------------------------------------------------------

-- Thêm Giảng viên
INSERT INTO Instructor (InstructorID, FullName, Email) VALUES 
(1, N'Nguyễn Văn A', 'nva@university.edu.vn'),
(2, N'Trần Thị B', 'ttb@university.edu.vn'),
(3, N'Lê Hoàng C', 'lhc@university.edu.vn'),
(4, N'Phạm Minh D', 'pmd@university.edu.vn'),
(5, N'Vũ Phương E', 'vpe@university.edu.vn');

-- Thêm Sinh viên
INSERT INTO Student (StudentID, FullName, DateOfBirth, Email) VALUES 
(101, N'Nguyễn Anh Tuấn', '2003-05-15', 'tuan.na@gmail.com'),
(102, N'Lê Minh Hương', '2003-11-20', 'huong.lm@gmail.com'),
(103, N'Trần Quốc Bảo', '2002-02-10', 'bao.tq@gmail.com'),
(104, N'Phạm Thùy Linh', '2004-08-25', 'linh.pt@gmail.com'),
(105, N'Hoàng Đức Duy', '2003-01-30', 'duy.hd@gmail.com');

-- Thêm Khóa học
INSERT INTO Course (CourseID, CourseName, Description, NumSessions, InstructorID) VALUES 
(201, N'Lập trình SQL', N'Cơ bản về SQL', 12, 1),
(202, N'Cấu trúc dữ liệu', N'Giải thuật và CTDL', 15, 2),
(203, N'Phát triển Web', N'HTML, CSS, JS', 20, 1),
(204, N'Trí tuệ nhân tạo', N'Nhập môn AI', 18, 3),
(205, N'Mạng máy tính', N'Căn bản về Network', 12, 4);

-- Thêm Đăng ký học
INSERT INTO Enrollment (StudentID, CourseID, EnrollDate) VALUES 
(101, 201, '2023-09-01'),
(101, 202, '2023-09-01'),
(102, 201, '2023-09-02'),
(103, 203, '2023-09-03'),
(104, 205, '2023-09-05');

-- Thêm Kết quả học tập
INSERT INTO Score (StudentID, CourseID, MidtermScore, FinalScore) VALUES 
(101, 201, 8.5, 9.0),
(101, 202, 7.0, 8.0),
(102, 201, 6.5, 7.5),
(103, 203, 9.0, 9.5),
(104, 205, 5.5, 6.0);
GO

------------------------------------------------------------------
-- PHẦN III: CẬP NHẬT DỮ LIỆU
------------------------------------------------------------------

-- 1. Cập nhật email cho một sinh viên
UPDATE Student SET Email = 'tuan.new@gmail.com' WHERE StudentID = 101;

-- 2. Cập nhật mô tả cho một khóa học
UPDATE Course SET Description = N'SQL nâng cao và tối ưu' WHERE CourseID = 201;

-- 3. Cập nhật điểm cuối kỳ cho một sinh viên
UPDATE Score SET FinalScore = 8.5 WHERE StudentID = 102 AND CourseID = 201;
GO

------------------------------------------------------------------
-- PHẦN IV: XÓA DỮ LIỆU
------------------------------------------------------------------

-- Để xóa một lượt đăng ký, cần xóa điểm liên quan trước do ràng buộc khóa ngoại
DELETE FROM Score WHERE StudentID = 104 AND CourseID = 205;
DELETE FROM Enrollment WHERE StudentID = 104 AND CourseID = 205;
GO

------------------------------------------------------------------
-- PHẦN V: TRUY VẤN DỮ LIỆU
------------------------------------------------------------------

-- 1. Xem danh sách sinh viên
SELECT * FROM Student;

-- 2. Xem danh sách giảng viên
SELECT * FROM Instructor;

-- 3. Xem danh sách khóa học
SELECT * FROM Course;

-- 4. Xem chi tiết các lượt đăng ký (Hiển thị tên SV và tên Khóa)
SELECT S.FullName AS StudentName, C.CourseName, E.EnrollDate
FROM Enrollment E
JOIN Student S ON E.StudentID = S.StudentID
JOIN Course C ON E.CourseID = C.CourseID;

-- 5. Xem bảng điểm chi tiết
SELECT S.FullName AS StudentName, C.CourseName, SC.MidtermScore, SC.FinalScore
FROM Score SC
JOIN Student S ON SC.StudentID = S.StudentID
JOIN Course C ON SC.CourseID = C.CourseID;