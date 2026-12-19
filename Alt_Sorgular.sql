Select e.ename,e.sal from emp e, dept

Select e.ename, e.deptno,e.sal from emp e 
where e.sal=
(Select MIN(e2.sal) from emp e2 where e2.deptno=e.deptno)

Select e.empno, e.ename, e.deptno from emp e wwhere

--“Muhasebe” bölümünde çalışan personelin isim, maaş ve %10zamlı maaş
--bilgilerini ad, ücret, zam başlığı ile listeleten ifadeyi yazınız.
--dept nosu 10 olan lar muhasebe
select e.ename as ad,e.sal as ücret,e.sal*1.1 as zam
from emp e,dept d where e.deptno=d.deptno and d.dname='ACCOUNTING';

Select e.ename,e.sal, e.sal*1.1 as "zamli maas" from emp e inner join dept d on e.deptno=d.deptno 
where d.dname='ACCOUNTING'

--610 nolu siparişi veren müşterinin adı?  cust id ile  birleştirecez
Select c.name from ord o,customer c where o.custid=c.custid and o.ordid=610 
--alt sorgu ile
Select c.name from customer c where c.custid = (Select custid from ord where ordid=610)

-- "ACE TENNIS BALLS-6 PACK" isimli üründen kaç adet satılmıştır?
--with subquery
Select sum(qty) as "tane satildi" from item where prodid=
(Select prodid from product where descrip ='ACE TENNIS BALLS-6 PACK')

--with join
Select sum(qty) as "tane satildi" from item i inner join product p on i.prodid=p.prodid 
where descrip ='ACE TENNIS BALLS-6 PACK'

--Her üründen kaçar adet satılmıştır?
Select p.descrip "Urunler",sum(i.qty) "Toplam" from product p ,item i where p.prodid=i.prodid group by p.descrip

--1000 ve üzeri satılan ürünler ve kaçar adet satıldıklarını listeletiniz?
Select p.descrip, sum(i.qty) as "adet satildi" from product p, item i 
where p.prodid =i.prodid group by p.descrip having sum(i.qty)>=1000

-- ‘WOMENS SPORTS’ müşterisinin ‘ACE TENNIS BALLS-6 PACK’ ürününden kaç adet sipariş verdiğini bulunuz?

Select sum(i.qty) from item i inner join product p on p.prodid=i.prodid inner join ord o on i.ordid=o.ordid 
inner join customer c on c.custid=o.custid where c.name='WOMENS SPORTS' and p.descrip= 'ACE TENNIS BALLS-6 PACK' 

--“EMP ve SALGRADE tablolarından yararlanarak 30 nolu bölümdeki her bir personelin
--maaş derecesini bulunuz.”

Select e.ename, e.sal, s.grade from salgrade s, emp e where e.sal >=s.losal and e.sal <=s.hisal and e.deptno=30

--“Aynı meslekten (JOB) olup aynı maaşı (SAL) alan personelin isim, iş ve maaş listesini bulunuz.”

Select e1.ename, e1.job,e1.sal from emp e1, emp e2 where e1.job=e2.job and e1.sal=e2.sal AND E1.ENAME>E2.ENAME

--AltSorgular
--“Maaşı ortalama maaştan daha düşük olan personel kimlerdir?”

Select ENAME,sal from EMP where sal < (Select AVG(sal) from emp) 

--10 nolu bölümün maaş tutarlarından en az birinden büyük olan 20 nolu bölümdeki personelin
--isim ve maaş bilgisini listeleyiniz.

Select ename,sal from emp where deptno=20 and sal> any (Select sal from emp where deptno=10)

--Eğer altsorgudan tek değer döner ise =, <, > karşılaştırmaları yapılabilir
--Eğer altsorgudan birden fazla değer döner ise o zaman "in, any, all" gibi
--anahtar kelimeler kullanılabilir

--Ortalama maaşa eşit maaş alan personeli listeleyiniz.

Select * from emp where sal = (select avg(sal) from emp)

--Aynı meslekten olan personel arasında; ortalama maaşa eşit maaş alan personeli bulunuz?
Select * from emp e where e.sal = (select avg(e2.sal) from emp e2 where e2.job=e.job)








