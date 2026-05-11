USE RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE ProcessEquipmentPurchase
(
	IN p_patient_id INT  , 
    IN p_product_id INT , 
    IN p_quantity DECIMAL(10,2),
    OUT p_message VARCHAR(255)
)	
	
    
	BEGIN 
		
        DECLARE v_stock INT ;-- số lượng 
        DECLARE v_price DECIMAL(10,2);
		DECLARE v_total DECIMAL(10,2);
		DECLARE v_balance DECIMAL(10,2);
		DECLARE v_status VARCHAR(20);
        
        
        DECLARE EXIT HANDLER FOR SQLEXCEPTION 
        BEGIN 
			ROLLBACK ; 
            SELECT 'TRANSACTION đã trả về vì giao dịch thất bại!!!'; 
		END; 
        START TRANSACTION ; 
			SELECT price,stock INTO v_price,v_stock 
            FROM Products 
            WHERE product_id = p_product_id
            FOR UPDATE ; 
            
             -- Kiểm tra tồn kho
             IF v_stock < p_quantity THEN
				SET p_message = 'Thất bại: Kho không đủ sản phẩm';
			ROLLBACK;
            ELSE

        -- Tính tổng tiền
        SET v_total = v_price * p_quantity;

        -- Lấy thông tin ví + khóa dòng
        SELECT balance, status
        INTO v_balance, v_wallet_status
        FROM Wallets
        WHERE patient_id = p_patient_id
        FOR UPDATE;

        -- Kiểm tra trạng thái ví
        IF v_wallet_status = 'Inactive' THEN

            SET p_message = 'Thất bại: Ví đang bị khóa';
            ROLLBACK;

        -- Kiểm tra số dư
        ELSEIF v_balance < v_total THEN

            SET p_message = 'Thất bại: Số dư ví không đủ';
            ROLLBACK;

        ELSE

            -- Trừ kho
            UPDATE Products
            SET stock = stock - p_quantity
            WHERE product_id = p_product_id;

            -- Trừ ví
            UPDATE Wallets
            SET balance = balance - v_total
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message = 'Thành công: Đã xử lý đơn hàng';

        END IF;

    END IF;

            
            
		
    END // 
DELIMITER ; 


