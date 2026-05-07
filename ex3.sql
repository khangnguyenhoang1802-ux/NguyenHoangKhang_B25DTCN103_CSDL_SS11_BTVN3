      
delimiter //

drop procedure if exists calculatehospitaldischargefee //

create procedure calculatehospitaldischargefee(
    in p_total_cost decimal(18,2),
    in p_patient_type varchar(10),
    out p_final_amount decimal(18,2),
    out p_message varchar(100)
)
begin
    -- bước 1: chặn dữ liệu âm
    if p_total_cost < 0 then
        set p_final_amount = 0;
        set p_message = 'lỗi: chi phí không hợp lệ';
    else
        -- bước 2: tính toán dựa trên diện bệnh nhân
        case p_patient_type
            when 'bhyt' then
                set p_final_amount = p_total_cost * 0.2;
            when 'vip' then
                set p_final_amount = p_total_cost * 0.9;
            when 'thuong' then
                set p_final_amount = p_total_cost;
            else
                set p_final_amount = p_total_cost; -- mặc định nếu nhập sai diện bệnh nhân
        end case;
        
        -- bước 3: thông báo thành công
        set p_message = 'đã tính toán xong';
    end if;
end //

delimiter ;

-- trường hợp 1: bảo hiểm y tế (giảm 80% của 1.000.000 -> còn 200.000)
call calculatehospitaldischargefee(1000000, 'bhyt', @amount1, @msg1);
select @amount1 as amount, @msg1 as message;

-- trường hợp 2: bệnh nhân vip (giảm 10% của 1.000.000 -> còn 900.000)
call calculatehospitaldischargefee(1000000, 'vip', @amount2, @msg2);
select @amount2 as amount, @msg2 as message;

-- trường hợp 3: bệnh nhân thường (giữ nguyên 1.000.000)
call calculatehospitaldischargefee(1000000, 'thuong', @amount3, @msg3);
select @amount3 as amount, @msg3 as message;

-- trường hợp 4: chặn lỗi chi phí âm (-500.000 -> trả về 0 và báo lỗi)
call calculatehospitaldischargefee(-500000, 'bhyt', @amount4, @msg4);
select @amount4 as amount, @msg4 as message;

    