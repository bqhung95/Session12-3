create database Session12;
create schema s12;
create table s12.product(
    product_id serial primary key,
    name varchar(50),
    stock int
);

create table s12.sale(
    sale_id serial primary key,
    product_id int references s12.product(product_id),
    quantity int
);

INSERT INTO s12.product (name, stock) VALUES
          ('Laptop Dell XPS', 15),
          ('iPhone 14 Pro', 25),
          ('Samsung Galaxy S23', 18),
          ('Tai nghe Sony WH-1000XM5', 40),
          ('Bàn phím cơ Logitech', 30),
          ('Chuột không dây Razer', 22),
          ('Màn hình LG 27 inch', 10),
          ('USB 64GB Kingston', 100),
          ('Ổ cứng SSD 1TB Samsung', 12),
          ('Loa Bluetooth JBL', 8);


create or replace function check_stock_after_insert()
returns trigger as $$
declare stock_v2 int;
begin
    select stock into stock_v2
    from s12.product
    where product_id = new.product_id
    for update;

    if not found then
        raise exception 'không có ID nào';
    end if;

    if stock_v2 < new.quantity then
        raise exception 'Số lượng không đủ chỉ còn %, cần thêm %',stock_v2, (new.quantity - stock_v2);
    end if;

    update s12.product
    set stock = stock - new.quantity
    where product_id = new.product_id;

    return new;

end;
$$ language plpgsql;


create trigger trg_check_stock_after_inser
after insert on s12.sale
for each row
execute function check_stock_after_insert();


insert into s12.sale (product_id, quantity)
values (2,20);

select * from s12.sale;

select * from s12.product;
