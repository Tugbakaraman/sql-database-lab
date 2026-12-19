--SEERIAL: Otomatik artan tamsayı (otomatik sequence oluşturur) 1'den başlar
--CREATE TABLE emp(id SERIAL PRIMARY KEY, ad TEXT);

--UUID: Evrensel benzersiz tanımlayıcı
--DECLARE id UUID := gen_random_uuid();

--DECLARE: Diyelim ki DEPT tablosundaki 20 numaralı departmanın ortalama maaşını bulmak, bunu şirket genel ortalamasıyla
--(EMP) kıyaslamak ve duruma göre ekrana (log/çıktıya) durum mesajı basmak istiyoruz. DECLARE ile ara değerleri tutan 
--değişkenler tanımlarız
DO $$
DECLARE
	v_deptno	emp.deptno%TYPE		:=20; --hedef departman numarası
	v_dept_ort  NUMERIC(10,2);
	v_genel_ort NUMERIC(10,2);
	v_fark 		NUMERIC(10,2);
BEGIN
	Select AVG(sal) INTO v_dept_ort from emp where deptno=v_deptno;

	Select AVG(sal) INTO v_genel_ort from emp;

	v_fark:=v_genel_ort - v_dept_ort;

	IF v_fark<0 THEN
		RAISE NOTICE 'Dept % ortalaması %, genel ortalamanın % altında',v_deptno,v_dept_ort,ABS(v_fark);

	ELSE 
		RAISE NOTICE 'Dept % ortalaması %, genel ortalamanın % üzerinde veya eşit',v_deptno,v_dept_ort,ABS(v_fark);
	END IF;
END;
$$;

--Functions: Fonksiyon, bir değer veya bir dizi satır döndüren, yeniden kullanılabilir bir veritabanı rutinidir. 
CREATE FUNCTION select_dept(deptnos INTEGER)
RETURNS TABLE(empno INTEGER,ename VARCHAR(10))
LANGUAGE plpgsql AS $$
BEGIN 
	RETURN QUERY 
	Select e.empno,e.ename from emp e where e.deptno=deptnos;
END;
$$;
SELECT * FROM select_dept(10);

CREATE FUNCTION Faktoriyel(a INT)
RETURNS INT
LANGUAGE plpgsql
AS $$
DECLARE i INT :=1;
DECLARE j INT :=1;
BEGIN 
	WHILE i<=a LOOP
		j:=j*i;
		i:=i+1;
		END LOOP;
		RETURN j;
END; 
$$;
select Faktoriyel(5);

-- Çalışanlara her ay ödenecek toplam maaşı döndüren bir fonksiyon.
CREATE OR REPLACE FUNCTION f_Toplam_Maas()
RETURNS INT
LANGUAGE plpgsql AS $$
DECLARE toplam_maas INT :=0;
BEGIN
	Select sum(sal) INTO toplam_maas from emp;
	Return toplam_maas;
END;
$$;
Select f_Toplam_Maas()

--Stored Procedure: Tekrarlanan işleri tek yerde toplamak: Zam yapma, stok düşme, aylık rapor üretme gibi birden fazla 
--adımlı işlemleri tek noktada tutar.

CREATE OR REPLACE PROCEDURE dept_zam_yap(
    p_deptno INT,
    p_oran   NUMERIC(5,2)
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE emp
       SET sal = ROUND(sal * (1 + p_oran / 100.0), 2) --ROUND ile yuvarlama yaptık
     WHERE deptno = p_deptno;

    RAISE NOTICE 'Dept % için %%% oranında zam uygulandı.', p_deptno, p_oran;
END;
$$;
--Çalıştırma
CALL dept_zam_yap(20, 10);
--Silme
DROP PROCEDURE IF EXISTS dept_zam_yap(INT, NUMERIC);

--öğrenci tablosundaki bir satırı değiştirir. 

CREATE OR REPLACE PROCEDURE update_address(p_custid INT,p_address customer.address%TYPE)
LANGUAGE plpgsql AS $$
BEGIN
	UPDATE customer SET address=p_address where custid=p_custid;
END;
$$;

CALL update_address(100,'345 VIEWRIDGE')

--Güncellemeden önce girişi kontrol etmek için IF ifadesini kullan. RAISE EXCEPTION geçersiz değerleri reddeder.

CREATE OR REPLACE PROCEDURE set_sal(p_empno INT, p_sal NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
	IF p_sal IS NULL OR p_sal NOT BETWEEN 0 AND 6000 THEN
		RAISE EXCEPTION 'Invalid sal';
	END IF;

	Update emp SET sal=p_sal where empno=p_empno;
END;
$$;

CALL set_sal(7839,50000)
DROP PROCEDURE IF EXISTS set_sal(INT,NUMERIC)

--Maaş aralığına göre çalışanları döngüyle yazdır

CREATE OR REPLACE PROCEDURE sp_EmpMaas(p_min NUMERIC,p_max NUMERIC)
LANGUAGE plpgsql AS $$
DECLARE r RECORD; --tek bir tablo satırını tutabilen esnek bir kayıt değişkeni tanımla
BEGIN
	FOR r IN  
		Select ename,sal from emp where sal BETWEEN p_min AND p_max ORDER BY sal
	LOOP
		RAISE NOTICE 'Personel: %, Maaş: %',r.ename,r.sal;
	END LOOP;
END;
$$;
CALL sp_EmpMaas(1000,3000);

------------------------------------------
CREATE OR REPLACE FUNCTION f_EmpMaas(p_min NUMERIC,p_max NUMERIC)
RETURNS TABLE(enames TEXT,salgrade NUMERIC)
LANGUAGE plpgsql AS $$
BEGIN
	RETURN QUERY
	Select ename::TEXT,sal from emp where sal between p_min and p_max order by sal;
END;
$$;

Select * from f_EmpMaas(1000,3000)
DROP FUNCTION  f_EmpMaas(NUMERIC,NUMERIC)

--TRIGGERS
--denetim tablosunun kurulması log
CREATE TABLE grade_log(id INTEGER, old_grade NUMERIC,
new_grade NUMERIC);

--TRIGGER fonksiyonunun yazılması
CREATE FUNCTION log_grade() RETURNS trigger LANGUAGE plpgsql
AS $$
BEGIN
INSERT INTO grade_log VALUES (NEW.id, OLD.grade,
NEW.grade);
RETURN NULL; --AFTER tetikleyicilerde dönüş değeri satırın yazılmasını etkilemez. Tablodaki güncelleme zaten gerçekleşmiştir.
--BEFORE tetikliyiciler null döndürmek işlemi iptal ederdi
END;
$$;
--Tetikleyicinin tabloya bağlanması
CREATE TRIGGER audit_grade AFTER UPDATE ON student
FOR EACH ROW WHEN (OLD.grade IS DISTINCT FROM NEW.grade) 
--IS DISTINCT FROM, iki değeri NULL duyarlı şekilde karşılaştıran operatördür; "farklı mı?"
EXECUTE FUNCTION log_grade(); --Koşul sağlandığında hangi tetikleyici fonksiyonunun çağrılacağını bağlar.

--ORNEK
--“ord” tablosuna eklenen bir "ACE TENNIS BALLS-3 PACK" tutarı (adet*bfiyat) veya bu tablodaki var olan bir 
--"ACE TENNIS BALLS-3 PACK" ait yapılan düzenlemelerdeki yeni tutarı “ord” tablosunun “total” alanına yansıtan 
--bir tetikleyici yazınız

CREATE OR REPLACE FUNCTION f_product() RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN 
	IF TG_OP = 'INSERT' THEN
		INSERT INTO ord VALUES()

--ord->item
select * from ord
