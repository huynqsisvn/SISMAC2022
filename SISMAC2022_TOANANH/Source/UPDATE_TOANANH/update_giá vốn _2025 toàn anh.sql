SELECT C.STT_REC,C.STT_REC0,C.ngay_ct,c.ma_ct, c.ma_lo, c.ma_vt, 
       ISNULL(b.gia_nhap, 0) AS gia_nhap, 
       c.gia, c.gia_nt
FROM ct81 c
INNER JOIN (
    -- Lấy giá trị gia_nhap theo ma_lo và ma_vt
    SELECT a.ma_lo, 
           a.ma_vt,
           ISNULL(b.gia_nhap, 0) AS gia_nhap
    FROM dmlo a
    LEFT JOIN (
        -- Chọn giá cao nhất từ ct71 và cdvtvv
        SELECT ma_lo, ma_vt, MAX(gia0) AS gia_nhap
        FROM (
            -- Lấy giá từ ct71 theo ma_lo và ma_vt
            SELECT ma_lo, ma_vt, gia0
            FROM ct71
            WHERE ma_lo <> ''
            UNION
            -- Lấy giá từ cdvtvv theo ma_lo và ma_vt
            SELECT ma_lo, ma_vt, du00 / NULLIF(ton00, 0) AS gia0
            FROM cdvtvv
            WHERE ma_lo <> '' AND ton00 > 0
        ) AS subquery
        GROUP BY ma_lo, ma_vt
    ) AS b
    ON a.ma_lo = b.ma_lo AND a.ma_vt = b.ma_vt
) AS b
ON c.ma_lo = b.ma_lo AND c.ma_vt = b.ma_vt
WHERE  YEAR(NGAY_CT) = 2024 AND GIA <> gia_nhap;



UPDATE c
SET 
    c.gia = ISNULL(b.gia_nhap, 0),
    c.gia_nt = ISNULL(b.gia_nhap, 0)
FROM ct81 c
INNER JOIN (
    -- Lấy giá trị gia_nhap theo ma_lo và ma_vt
    SELECT a.ma_lo, 
           a.ma_vt,
           ISNULL(b.gia_nhap, 0) AS gia_nhap
    FROM dmlo a
    LEFT JOIN (
        -- Chọn giá cao nhất từ ct71 và cdvtvv
        SELECT ma_lo, ma_vt, MAX(gia0) AS gia_nhap
        FROM (
            -- Lấy giá từ ct71 theo ma_lo và ma_vt
            SELECT ma_lo, ma_vt, gia0
            FROM ct71
            WHERE ma_lo <> ''
            UNION
            -- Lấy giá từ cdvtvv theo ma_lo và ma_vt
            SELECT ma_lo, ma_vt, du00 / NULLIF(ton00, 0) AS gia0
            FROM cdvtvv
            WHERE ma_lo <> '' AND ton00 > 0
        ) AS subquery
        GROUP BY ma_lo, ma_vt
    ) AS b
    ON a.ma_lo = b.ma_lo AND a.ma_vt = b.ma_vt
) AS b
ON c.ma_lo = b.ma_lo AND c.ma_vt = b.ma_vt
WHERE (c.GIA = 0 OR c.GIA_NT = 0)  
    AND YEAR(c.NGAY_CT) = 2024;


	select * from Options  where name like '%M_QL_LO_CK%'
