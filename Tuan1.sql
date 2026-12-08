--Câu 1: What is the total amount each customer spent at the restaurant?
--sử dụng bảng sales và menu 
--vì giá tiền(price) nằm ở bảng menu còn khách hàng(customer_id) nằm ở bảng sales ta nối hai bảng qua cột chung product_id
--dùng SUM để tính tổng tất cả các món đã mua SUM(m.price)
--đề hỏi (mỗi khách hàng): gom nhóm (GROUP BY)
--sắp xếp(ORDER BY)
SELECT s.customer_id, SUM(price) AS total_spent 
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id

--Câu 2: How many days has each customer visited the restaurant?
--Đếm số ngày không trùng lặp dùng COUNT(DISTINCT...) 
--đề hỏi (mỗi khách hàng): gom nhóm (GROUP BY)
--sắp xếp(ORDER BY)
SELECT customer_id, COUNT(DISTINCT order_date) AS visit_count
FROM sales
GROUP BY customer_id
ORDER BY customer_id

--Câu 3: What was the first item from the menu purchased by each customer?
--sử dụng bảng sales và menu 
--WITH ranker_orders khởi tạo một bảng tạm thời
--DENSE_RANK() OVER(.. dùng để đánh số thứ hạng (1, 2, 3...)
--PARTITION BY s.customer_id Chia dữ liệu thành từng nhóm riêng biệt theo từng khách hàng.
--WHERE rnk = 1 chỉ dữ lại những dòng có thứ hạng = 1
WITH ranker_orders AS(
	SELECT s.customer_id, m.product_name,
	DENSE_RANK() OVER(
		PARTITION BY s.customer_id
		ORDER BY s.order_date ASC
	) AS rnk
	FROM sales s
	JOIN menu m ON s.product_id = m.product_id
) 
SELECT DISTINCT customer_id, product_name AS firts_item
FROM ranker_orders 
WHERE rnk = 1
ORDER BY customer_id

--Câu 4: What is the most purchased item on the menu and how many times was it purchased by all customers?
--sử dụng bảng sales và menu 
--vì tên sản phẩm(product_name) nằm ở bảng menu còn khách hàng(customer_id) nằm ở bảng sales ta nối hai bảng qua cột chung product_id
--Gom nhóm theo m.product_name và tính tổng số lần mua bằng COUNT(s.product_id)
--Sắp xếp số lượng giảm dần ORDER BY...DESC và Dùng TOP 1 để lấy ra món được mua nhiều nhất
SELECT TOP 1 m.product_name, COUNT(s.product_id) AS total_purchases
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY m.product_name
ORDER BY total_purchases DESC;

--Câu 5: Which item was the most popular for each customer?
--sử dụng bảng sales và menu 
--COUNT(s.product_id) AS order_count để đếm số lần khách mua từng món trong từng món
--DENSE_RANK() OVER( đánh số thứ hạng (1, 2, 3...) giữ nguyên các món có số lần mua bằng nhau
--PARTITION BY s.customer_id Chia dữ liệu thành từng nhóm riêng biệt theo từng khách hàng.
--ORDER BY COUNT(s.product_id) DESC: Xếp hạng dựa trên số lần mua giảm dần (DESC) — món được mua nhiều lần nhất sẽ có số lần lớn nhất nên nhận hạng 1
WITH item_count AS(
	SELECT s.customer_id, m.product_name,
	COUNT(s.product_id) AS order_count,
		DENSE_RANK() OVER(
		PARTITION BY s.customer_id
		ORDER BY COUNT (m.product_name) DESC
	)AS rnk
	FROM sales s
	JOIN menu m ON m.product_id = s.product_id
	GROUP BY s.customer_id, m.product_name
)
SELECT customer_id, product_name, order_count
FROM item_count
WHERE rnk = 1
ORDER BY customer_id

--Câu 6: Which item was purchased first by the customer after they became a member?
--sử dụng bảng sales và menu và member
--DENSE_RANK() OVER ( đánh số xếp hạng (1, 2, 3...)
--PARTITION BY s.customer_id Chia dữ liệu thành từng nhóm riêng biệt theo từng khách hàng.
--ORDER BY s.order_date ASC sắp xếp tăng dần để ngày sớm nhất/cũ nhất sau khi trờ thành hội viên được đánh hạng 1
--WHERE s.order_date >= mb.join_date ngày mua hàng phải lớn hơn ngày gia nhập để ko lấy lại các món đã mua trước ngày gia nhập
WITH after_join AS(
	SELECT s.customer_id, m.product_name,
	DENSE_RANK() OVER (
		PARTITION BY s.customer_id
		ORDER BY s.order_date ASC
	)AS rnk
	FROM sales s
	JOIN menu m ON s.product_id = m.product_id
	JOIN members mb ON s.customer_id = mb.customer_id
	WHERE s.order_date >= mb.join_date
)
SELECT DISTINCT customer_id, product_name AS last_item_before_join
FROM after_join
WHERE rnk = 1
ORDER BY customer_id

--Câu 7: Which item was purchased just before the customer became a member?
--sử dụng bảng sales và menu và member
--DENSE_RANK() OVER ( đánh số xếp hạng (1, 2, 3...)
--PARTITION BY s.customer_id Chia dữ liệu thành từng nhóm riêng biệt theo từng khách hàng.
--ORDER BY s.order_date ASC sắp xếp tăng dần để ngày sớm nhất/cũ nhất sau khi trờ thành hội viên được đánh hạng 1
--WHERE s.order_date < mb.join_date ngày mua hàng phải bé hơn ngày gia nhập để không lấy các món đã mua sau ngày gia nhập.
WITH before_join AS(
	SELECT s.customer_id, m.product_name,
	DENSE_RANK() OVER (
		PARTITION BY s.customer_id
		ORDER BY s.order_date ASC
	)AS rnk
	FROM sales s
	JOIN menu m ON s.product_id = m.product_id
	JOIN members mb ON s.customer_id = mb.customer_id
	WHERE s.order_date < mb.join_date
)
SELECT DISTINCT customer_id, product_name AS last_item_before_join
FROM before_join
WHERE rnk = 1
ORDER BY customer_id

-- Câu 8: What is the total items and amount spent for each member before they became a member?
--sử dụng bảng sales và menu và member
--COUNT(s.product_id) AS tottal_items dùng để đếm tất cả mặt hàng mà một khách hàng đã mua
--SUM(m.price) AS total_amount tổng cộng tất cả giá của mặt hàng đã mua 
--vì đề bài ghi trươc khi gia nhập WHERE s.order_date >= mb.join_date ngày mua phải lớn hơn ngày gia nhập để loại bỏ các mặt hàng đã mua trước khi gia nhập
--GROUP BY s.customer_id gom nhóm
--ORDER BY s.customer_id sắp xếp (A -> B ...)
SELECT s.customer_id,
	COUNT(s.product_id) AS tottal_items,
	SUM(m.price) AS total_amount
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN members mb  ON s.customer_id = mb.customer_id
WHERE s.order_date >= mb.join_date
GROUP BY s.customer_id
ORDER BY s.customer_id 

-- Câu 9: If each $1 spent equates to 10 points and sushi has a 2x points multiplier - how many points would each customer have?
--sử dụng bảng sales và menu 
--CASE ... END là biểu thức rẽ nhánh điều kiện
--WHEN m.product_name = 'sushi' THEN m.price * 20 khi tên sản phẩm là sushi thì giá x20
--ELSE ngược lại thì giá nhân 10
--GROUP BY s.customer_id gom nhóm
--ORDER BY s.customer_id sắp xếp (A -> B ...
SELECT s.customer_id,
	SUM(
		CASE
			WHEN m.product_name = 'sushi' THEN m.price * 20
			ELSE m.price * 10
		END
	)as total_ponits
FROM sales s
JOIN menu m ON s.product_id = m.product_id
GROUP BY s.customer_id
ORDER BY s.customer_id

-- Câu 10: In the first week after a customer joins the program (including their join date) they earn 2x points on all items, not just sushi - how many points do customer A and B have at the end of January?
--sử dụng bảng sales và menu và member
--CASE ... END là biểu thức rẽ nhánh điều kiện
--WHEN s.order_date >= mb.join_date đơn hàng mua từ ngày gia nhấp trở đi (không tính đơn mua trươc khi làm thành viên)
--AND  s.order_date <= DATEADD(day, 6, mb.join_date) và đơn mua sau khi trờ thành thành viên không lớn hơn 7 ngày 
--ELSE ngược lại thì giá nhân 10
--WHERE s.customer_id IN ('A', 'B') AND s.customer_id <= '2021-01-31' lấy A VÀ B và chỉ lấy trong tháng 1
SELECT s.customer_id,
	SUM(
		CASE
		    WHEN s.order_date >= mb.join_date
			AND  s.order_date <= DATEADD(day, 6, mb.join_date) THEN m.price * 20
			WHEN m.product_name = 'sushi' THEN m.price * 20
			ELSE m.price * 10
		END
	)AS total_point_end_of_January
FROM sales s
JOIN menu m ON s.product_id = m.product_id
JOIN members mb ON s.customer_id = mb.customer_id
WHERE s.customer_id IN ('A', 'B') AND s.order_date <= '2021-01-31'
GROUP BY s.customer_id
ORDER BY s.customer_id
