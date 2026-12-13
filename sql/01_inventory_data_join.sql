create database test_env

use test_env

select*from [dbo].[Products]

select*from [dbo].[Test+Environment+Inventory+Dataset]

select a.[Order_Date_DD_MM_YYYY],a.Product_ID, a.Availability, a.Demand, b.product_name, b.unit_price

from [Test+Environment+Inventory+Dataset] as a left join products as b on a.Product_ID=b.Product_ID

select * into new_table from
(select a.[Order_Date_DD_MM_YYYY],a.Product_ID, a.Availability, a.Demand, b.product_name, b.unit_price

from [Test+Environment+Inventory+Dataset] as a left join products as b on a.Product_ID=b.Product_ID) x

select * from new_table




