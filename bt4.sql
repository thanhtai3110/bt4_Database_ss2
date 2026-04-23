-- 1. Phân tích & Đề xuất (2 giải pháp DDL)
-- Giải pháp 1: ALTER trực tiếp cột
ALTER TABLE USERS 
MODIFY Phone VARCHAR(15);


-- Ý tưởng: Đập thẳng vào cột hiện tại, đổi kiểu từ INT → VARCHAR.

-- Giải pháp 2: Tạo cột mới + migrate dữ liệu
ALTER TABLE USERS ADD Phone_new VARCHAR(15);

UPDATE USERS 
SET Phone_new = CONCAT('0', Phone);

ALTER TABLE USERS DROP COLUMN Phone;

ALTER TABLE USERS CHANGE Phone_new Phone VARCHAR(15);


-- Ý tưởng:

-- Tạo cột mới đúng chuẩn
-- Chuyển dữ liệu + sửa lỗi mất số 0
-- Xóa cột cũ, rename lại
-- 2. So sánh & lựa chọn
-- Tiêu chí	Giải pháp 1 (ALTER trực tiếp)	Giải pháp 2 (Cột mới)
-- Độ đơn giản	Rất đơn giản	Phức tạp hơn
-- Thời gian thực thi	Nhanh (nhưng lock bảng)	Chậm hơn
-- Downtime	Có nguy cơ cao	Có thể giảm
-- Sửa lỗi mất số 0	❌ Không	✅ Có
-- An toàn dữ liệu	Trung bình	Cao
-- Khả năng rollback	Khó	Dễ
-- 3. Chốt giải pháp

-- Nếu chỉ đổi kiểu → giải pháp 1.
-- Nhưng đời không đơn giản vậy, vì dữ liệu đã sai ngay từ đầu (mất số 0).

-- => Chọn Giải pháp 2
-- Vì:

-- Sửa luôn dữ liệu lỗi
-- An toàn hơn với hệ thống lớn (2 triệu record không phải chuyện đùa)
-- 4. Câu lệnh DDL cuối cùng (triển khai chuẩn, hạn chế sập hệ thống)
ALTER TABLE USERS 
ADD Phone_new VARCHAR(15),
ALGORITHM=INPLACE,
LOCK=NONE;


-- Sau đó (thực thi từng bước để tránh load lớn):

UPDATE USERS 
SET Phone_new = CONCAT('0', Phone)
WHERE Phone_new IS NULL;


-- Cuối cùng:

ALTER TABLE USERS 
DROP COLUMN Phone,
CHANGE Phone_new Phone VARCHAR(15);
