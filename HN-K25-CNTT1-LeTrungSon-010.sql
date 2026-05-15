CREATE DATABASE IF NOT EXISTS thihetmon;
USE thihetmon; 

CREATE TABLE customers (
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE())
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(50) NOT NULL,
    max_limit INT NOT NULL CHECK (max_limit > 0),
    base_premium INT NOT NULL CHECK (base_premium > 0)
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10), 
    package_id VARCHAR(10),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(50) CHECK (status IN ('Active', 'Expired', 'Cancelled')) NOT NULL,
	FOREIGN KEY fk_pol_customer (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY fk_pol_package (package_id) REFERENCES Insurance_Packages (package_id)
);

CREATE TABLE Claims (
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date DATE NOT NULL DEFAULT (CURRENT_DATE()),
    claim_amount INT NOT NULL, CHECK (claim_amount > 0),
    status VARCHAR(50) NOT NULL CHECK (status IN ('Pending','Approved','Rejected')) DEFAULT 'Pending' ,
	FOREIGN KEY (policy_id) REFERENCES Policies (policy_id)
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(20) 
);

INSERT INTO Customers (customer_id, full_name, phone_number, email, join_date) VALUES 
('C001' , 'Nguyen Hoang Long' , '0901112223' , 'long.nh@gmail.com' ,  '2024-01-15'),
('C002' , 'Tran Thi Kim Anh' , '0988877766' , 'anh.tk@yahoo.com' ,  '2024-03-10'),
('C003' , 'Le Hoang Nam' , '0903334445' , 'nam.lh@outlook.com' ,  '2025-05-20'),
('C004' , 'Pham Minh Duc' , '0355556667' , 'duc.pm@gmail.com' ,  '2025-08-12'),
('C005' , 'Hoang Thu Thao' , '0779998881' , 'thao.ht@gmail.com' ,  '2026-01-01');

INSERT INTO Insurance_Packages (package_id, package_name, max_limit, base_premium) VALUES 
('PKG01' , 'Bảo hiểm Sức khỏe Gold' , 500000000 , 5000000),
('PKG02' , 'Bảo hiểm Ô tô Liberty' , 1000000000 , 15000000),
('PKG03' , 'Bảo hiểm Nhân thọ An Bình' , 2000000000 , 25000000),
('PKG04' , 'Bảo hiểm Du lịch Quốc tế' , 100000000 , 1000000),
('PKG05' , 'Bảo hiểm Tai nạn 24/7' , 200000000 , 2500000);

INSERT INTO Policies (policy_id, customer_id, package_id, start_date, end_date, status) VALUES 
('POL101', 'C001' , 'PKG01' , '2024-01-15' , '2025-01-15' , 'Expired'),
('POL102', 'C002' , 'PKG02' , '2024-03-10' , '2026-03-10' , 'Active'),
('POL103', 'C003' , 'PKG03' , '2025-05-20' , '2035-05-20' , 'Active'),
('POL104', 'C004' , 'PKG04' , '2025-08-12' , '2025-09-12' , 'Expired'),
('POL105', 'C005' , 'PKG01' , '2026-01-01' , '2027-01-01' , 'Active');

INSERT INTO Claims (claim_id, policy_id, claim_date, claim_amount, status) VALUES 
('CLM901', 'POL102' , '2024-06-15', 12000000 , 'Approved'),
('CLM902', 'POL103' , '2025-10-20', 50000000 , 'Pending'),
('CLM903', 'POL101' , '2024-11-05', 5500000 , 'Approved'),
('CLM904', 'POL105' , '2026-01-15', 2000000 , 'Rejected'),
('CLM905', 'POL102' , '2025-02-10', 120000000 , 'Approved');

INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) VALUES 
('L001' , 'CLM901' , 'Đã nhận hồ sơ hiện trường' , '2024-06-15 09:00' ,'Admin_01'),
('L002' , 'CLM901' , 'Chấp nhận bồi thường xe tai nạn' , '2024-06-20 14:30' ,'Admin_01'),
('L003' , 'CLM902' , 'Đang thẩm định hồ sơ bệnh án' , '2025-10-21 10:00' ,'Admin_02'),
('L004' , 'CLM904' , 'Từ chối do lỗi cố ý của khách hàng' , '2026-01-16 16:00' ,'Admin_03'),
('L005' , 'CLM905' , 'Đã thanh toán qua chuyển khoản' , '2025-02-15 08:30' ,'Accountant_01');

-- cau 1
UPDATE insurance_packages
SET base_premium = base_premium * 1.15 
WHERE max_limit > 500000000; 

-- cau 2
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20';

-- cau 3 
SELECT * FROM policies
WHERE status = 'Active' AND end_date > '2026-01-01' AND end_date < '2026-12-31';

-- cau 4
SELECT
	full_name,
    email
FROM customers 
WHERE full_name LIKE '%Hoang%' AND join_date < '2025-01-01';

-- cau 5
SELECT * FROM claims 
ORDER BY claim_amount DESC 
LIMIT 3 OFFSET 1; 

-- cau 6 
SELECT
	c.full_name,
    ip.package_name,
    p.start_date,
    cl.claim_amount
FROM policies p
LEFT JOIN insurance_packages ip ON p.package_id = ip.package_id
LEFT JOIN customers c ON c.customer_id = p.customer_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id; 

-- cau 7 
SELECT 
	p.customer_id,
    SUM(cl.claim_amount) AS 'Tổng số tiền bồi thường'
FROM claims cl
LEFT JOIN policies p ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY p.customer_id
HAVING SUM(cl.claim_amount) > 50000000;

-- cau 8
SELECT
	ip.package_name,
    COUNT(p.package_id) AS TongKhachHang
FROM policies p
LEFT JOIN insurance_packages ip ON p.package_id = ip.package_id
GROUP BY ip.package_name
ORDER BY TongKhachHang DESC
LIMIT 1; 

-- cau 9 
CREATE INDEX idx_policy_status_date ON Policies (status, start_date);

-- cau 10
DROP VIEW IF EXISTS vw_customer_summary;

CREATE VIEW vw_customer_summary AS 
SELECT 	
	c.full_name,
    COUNT(p.policy_id) AS 'Số lượng hợp đồng đang sở hữu',
    SUM(ip.base_premium) AS 'Tổng phí bảo hiểm định kỳ phải trả'
FROM policies p
LEFT JOIN insurance_packages ip ON ip.package_id = p.package_id
LEFT JOIN customers c ON c.customer_id = p.customer_id
GROUP BY c.full_name;

SELECT * FROM vw_customer_summary; 

-- cau 11 
DROP TRIGGER IF EXISTS trg_after_claim_approved;

DELIMITER //
CREATE TRIGGER trg_after_claim_approved 
AFTER UPDATE ON claims 
FOR EACH ROW 
BEGIN 
	IF NEW.status = 'Approved' THEN 
		INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) 
        VALUES (log_id, claim_id, 'Payment processed to customer', NOW(), processor);
	END IF; 
END //
DELIMITER ;

-- cau 12 
DROP TRIGGER IF EXISTS cau12;

DELIMITER //
CREATE TRIGGER cau12 
BEFORE DELETE ON policies
FOR EACH ROW
BEGIN	
	IF OLD.status = 'Active' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Hợp đồng đang hoạt động không được xóa!';
	END IF;
END //
DELIMITER ;

-- cau 13
DROP PROCEDURE IF EXISTS sp_check_claim_limit; 

DELIMITER //
CREATE PROCEDURE sp_check_claim_limit (
	IN p_claim_id VARCHAR(10),
    IN p_package_id VARCHAR(10), 
    OUT message VARCHAR(100)
)
BEGIN 
	DECLARE v_claim_amount INT;
    DECLARE v_max_limit INT;
    
    SELECT claim_amount INTO v_claim_amount 
    FROM claims WHERE claim_id = p_claim_id;
    
    SELECT max_limit INTO v_max_limit
    FROM insurance_packages WHERE package_id = p_package_id; 
    
    IF v_claim_amount > v_max_limit THEN 
		SET message = 'Exceeded';
	ELSEIF v_claim_amount <= v_max_limit THEN
		SET message = 'Valid';
	END IF; 
END //
DELIMITER ;

CALL sp_check_claim_limit('CLM901', 'PKG01' , @message);
SELECT @message; 

-- cau 14
DROP PROCEDURE IF EXISTS sp_cancel_policy;

DELIMITER //
CREATE PROCEDURE sp_cancel_policy (
	IN p_policy_id VARCHAR(10),
	IN p_claim_id VARCHAR(10),
	OUT message VARCHAR(100)
)
BEGIN 
	START TRANSACTION;
		IF p_policy_id IS NULL THEN 
			SET message = 'Policy not found';
            ROLLBACK;
		ELSEIF p_claim_id IS NULL THEN 
			SET message = 'Invalid claim for policy';
			ROLLBACK;
		ELSE
			UPDATE policies
            SET status = 'Cancelled'
            WHERE p_policy_id = policy_id;
            
            INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor) 
			VALUES (log_id, claim_id, 'Customer requested cancellation', NOW(), processor);
		COMMIT;
    END IF;
    SET message = 'Cancelled successfully'; 
END //
DELIMITER ;

CALL sp_cancel_policy('POL101', 'CLM901', @message);
SELECT @message; 

-- Bouns bo sung dieu kien (end_date > start_date / Bang policies) 

DROP TRIGGER IF EXISTS chk_date;

DELIMITER //
CREATE TRIGGER chk_date 
BEFORE INSERT ON policies
FOR EACH ROW 
BEGIN
	IF NEW.end_date > NEW.start_date THEN 
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Ngày hết hạn hợp đồng không được nhỏ hơn ngày bắt đầu hợp đồng!';
	END IF;
END //
DELIMITER ;

