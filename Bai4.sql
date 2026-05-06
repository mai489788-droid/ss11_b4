/*
Phần A 
1. Định nghĩa I/O
- đầu vào : thông tin tra cứu ( ID , Phone )
- đầu ra : trả về công nợ và thông báo trạng thái 
2. Giải pháp 
- gp1 : sử dụng where 
- gp2 : sử dụng câu lệnh rẽ nhanh else if
- so sánh : 
+ gp1 : ngắn gọn xúc tích , có thể trả về nhiều kết quả nếu dữ liệu bị trùng lặp 
+ gp2 : viết dài hơn , độ chính xác cao , kiểm soát được thứ tự ưu tiên 
=> lựa chọn 2 
Phần B 
1. Kiểm tra đầu vào 
2. Tra cứu theo Id 
3. Tra cứu theo phone 
4. Xử lý kết quả
*/

-- code
USE RikkeiClinicDB;
drop procedure if exists GetPatientDebt ;
delimiter //
create procedure GetPatientDebt(
	in p_patient_id int ,
    in p_phone varchar(20) ,
    out p_total_debt decimal(18,2),
    out p_message varchar(255)
)
begin 
	set p_total_debt = null ;
    if p_patient_id is null and (p_phone is null or p_phone = '')  then
		set p_message = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu!';
	else
		if p_patient_id is not null then
			set p_total_debt = (select Balance 
								from Patients 
                                where PatientID = p_patient_id 
                                limit 1
								);
		else 
			set p_total_debt = (select Balance 
								from Patients 
                                where Phone = p_phone 
                                limit 1
								);
		end if;
        
		-- kich ban 2
        if p_total_debt is null then 
			set p_total_debt = 0 ;
            set p_message = 'Thông báo: Không tìm thấy bệnh nhân trong hệ thống.';
		else 
			set p_message = 'Tra cứu thành công.';
		end if ;
	end if ;
end //
delimiter ;

-- Chuẩn bị biến hứng kết quả
SET @debt = 0;
SET @msg = '';

-- (1) Chỉ truyền ID (Ví dụ ID = 5)
CALL GetPatientDebt(5, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0912345678', @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (3) Truyền NULL cả 2 (Kịch bản tiếp tân lười)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;

-- (4) Truyền dữ liệu không tồn tại (ID ảo)
CALL GetPatientDebt(9999, NULL, @debt, @msg);
SELECT @debt AS Debt, @msg AS Message;