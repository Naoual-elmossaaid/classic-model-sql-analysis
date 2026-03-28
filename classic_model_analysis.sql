--  ClassicModels SQL Portfolio Project
--  Author   : Naoual El Mossaaid
--  Database : PostgreSQL (classicmodels schema)


---- Produktsanalyse------

-- Top 10 Produkte nach Verkaufsmenge
select
    p.productCode                  as Produktcode,
    p.productName                  as Produktname,
    p.productLine                  as Produktlinie,
    sum(od.quantityOrdered)        as Verkaufsmenge 
	
from products p
inner join orderdetails od on od.productCode = p.productCode

group by p.productCode, p.productName, p.productLine
order by Verkaufsmenge desc
limit 10;

-- das günstigste, das teuerste und den durchschnittlichen Preis
--der Motorräder.

select max(buyprice) as teuerste,
avg(buyprice)as durschnittlische,
min(buyprice)as guenstigste
from products 
where productline = 'Motorcycles';


--Produkte, die noch von keinem Kunden bestellt wurden. 
 
select pr.productcode,
pr.productname
from products pr
left join orderdetails o using(productcode) 
where o.productcode is null; 



--Liste für alle unterschiedlichen Porsches folgende Informationen:
--Die Verkaufsmenge
--Den erwarteten Gewinn basierend auf dem MSRP
--(p.MSRP - p.buyPrice) * od.quantityOrdered
--Den tatsächlichen Gewinn basierend auf dem Verkaufspreis
--(od.priceEach - p.buyPrice) * od.quantityOrdered*/
with 
  cte_porschedaten as (

select * from ( select pr.productcode, pr.productname,
pr.msrp, pr.buyprice, o.quantityordered, o.priceeach
from products pr
inner join orderdetails o using(productcode)) 

where productname ilike ('%porsche%')) 


select productname,
sum(quantityordered) as verkaufte_menge , 
sum((msrp - buyprice) * quantityordered) as erwateter_gewimm,

sum((priceeach - buyprice) * quantityordered) as gewinn
from  cte_porschedaten 
group by productname;


--Produkte, die im Dezember 2003 verkauft wurden, aber nicht im Dezember 2004.

select * from 
(select od.productcode, count(od.productcode) as count2003
 from orders o

 inner join orderdetails od using(ordernumber) 

where extract(year from shippeddate) = 2003
and extract(month from shippeddate) = 12
group by od.productcode) p2003 

left join

( select od.productcode, count(od.productcode) as count2004 
 from orders o

 inner join orderdetails od using(ordernumber) 

where extract(year from shippeddate) = 2004
and extract(month from shippeddate) = 12
group by od.productcode) p2004 
using(productcode)

where p2004.count2004 is null;

-- Paare von Produkten, die häufig zusammen gekauft werden.

select
    p1.productcode as produkt1,
    p2.productcode as produkt2,
    count(*) as anzahl
from (
    select productcode, ordernumber
    from orderdetails) p1
   inner join (
    select productcode, ordernumber
    from orderdetails) p2
    on p1.ordernumber = p2.ordernumber 
    and p1.productcode < p2.productcode 
	group by produkt1, produkt2
    order by anzahl desc;

-- Top 10 Produkte nach Umsatz
select
    p.productCode                                   as Produktcode,
    p.productName                                   as Produktname,
    p.productLine                                   as Produktlinie,
    sum(od.quantityOrdered)                        as Verkaufsmenge,
    ROUND(sum(od.quantityOrdered * od.priceEach), 2) as Gesamtsumsatz,
    ROUND(avg(od.priceEach), 2)                    as Durchschnittspreis
from products p
join orderdetails od on od.productCode = p.productCode
join orders o        on o.orderNumber  = od.orderNumber
where o.status not in ('Cancelled', 'On Hold')
group by p.productCode, p.productName, p.productLine
order by Gesamtsumsatz desc
limit 10; 

--- Bestellungsanalyse----

--Bestellungen, die später versandt wurden,
--als ursprünglich gefordert.

select * from orders

where shippeddate > requireddate ;

--Die drei häufigsten Kommentare zu Bestellungen.

select comments, count(comments) as kommentare
from orders 
group by comments  
order by kommentare desc
limit 3 ;

-- Die durchschnittliche Zeit von der Auftragserteilung bis zur Auslieferung.
select avg(zeit) as durschchnitt 
 
from (select ordernumber, (shippeddate-orderdate) as zeit from orders);

-- Der durchschnittlichen Wert aller Bestellungen in 2004.

 select avg(wert) as durchschnitt
  from  (select 
        o.ordernumber,sum(od.quantityordered * od.priceeach) as wert
    from orders o
    inner join orderdetails od using (ordernumber)
    where extract(year from o.orderdate) = 2004   
    group by o.ordernumber);

--Bestellungen aus 2004, deren Bestellwert höher als
--der durchschnittlichen Bestellwert für 2004 ist.
select ordernumber, wert from

(select 
        o.ordernumber,sum(od.quantityordered * od.priceeach) as wert
    from orders o
    inner join orderdetails od using (ordernumber)
    where extract(year from o.orderdate) = 2004   
    group by o.ordernumber) 
	where wert > (select avg(wert) as durchschnitt
  from  (select 
        o.ordernumber,sum(od.quantityordered * od.priceeach) as wert
    from orders o
    inner join orderdetails od using (ordernumber)
    where extract(year from o.orderdate) = 2004   
    group by o.ordernumber));  

 
----Umsatzanalyse-----

-- Gesamt Umsätze pro Jahr.
select
    extract(year from o.orderDate)             as Bestellungsjahr,
    count(distinct o.orderNumber)              as Gesamtbestellung,
    sum(od.quantityOrdered * od.priceEach)     as Gesamtumsatz,
    ROUND(
        sum(od.quantityOrdered * od.priceEach)
        / count(distinct o.orderNumber), 2)    as Durchschnittspreis
from orders o
join orderdetails od on o.orderNumber = od.orderNumber
where o.status not in ('Cancelled', 'On Hold')
group by Bestellungsjahr
order by Bestellungsjahr; 


--Der Gesamtumsatz pro Kunde und den prozentualen Anteil am Gesamtumsatz.

select kunde, umsatz_pro_kunde, gesamtumsatz,
 
round(((umsatz_pro_kunde/gesamtumsatz)*100),2) as prozent_anteil
from
 
  (select kunde,  sum( quantityordered*priceeach) as umsatz_pro_kunde,
  
 sum(sum( quantityordered*priceeach)) over () as gesamtumsatz
 from

(select o.customernumber as kunde, od.quantityordered, od.priceeach 
 from orders o

inner join orderdetails od using(ordernumber))
group by kunde)
order by prozent_anteil desc ;

--Vergleich des monatlichen Umsatz von 2003 mit dem von 2004 und die Differenz.

select * , (s2004.umsatz2004 - s2003.umsatz2003) as Differenz
 from  (
 select 
  extract(month from shippeddate) as monat, 
  sum(quantityordered*priceeach) as umsatz2003 
  from orders 
  inner join orderdetails using(ordernumber)
  where extract(year from shippeddate) = 2003 
  group by monat) s2003
  inner join  
(
 select 
  extract(month from shippeddate) as monat, 
  sum(quantityordered * priceeach) as umsatz2004 
  from orders 
  inner join orderdetails using(ordernumber)
  where extract(year from shippeddate) = 2004 
  group by monat)  s2004 using(monat); 

--Der durchschnittliche Zahlungsbetrag pro Verkaufsperson für jeden Standort.
select city, country, count(distinct employeenumber) as anzahl_salesemp,
sum (amount) as zahlungsbetrag,
(sum (amount)/ count(distinct employeenumber)) as zahlung_pro_emp

from 

(select e.jobtitle, e.employeenumber, of.city, of.country, p.amount 
from offices of
inner join employees e using (officecode) 
inner join customers c on employeenumber = salesrepemployeenumber 
inner join payments p using(customernumber)

where jobtitle ='Sales Rep') 
group by city, country
order by anzahl_salesemp desc ;
  

--Das Sales-Mitglied, das den höchsten Zahlungsbetrag gemäß 
--`pm.amount` generiert.

select e.employeenumber,e.firstname, e.lastname, p.amount
from employees e
inner join customers c on c.salesrepemployeenumber = e.employeenumber
inner join payments p using (customernumber)
order by p.amount desc
limit 1 ;














