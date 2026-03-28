# classic-model-sql-analysis

This project contains SQL-based analysis of a sales database (ClassicModels).  
The goal is to explore product performance, customer behavior, and revenue trends.

---

##  Product Analysis

### Top 10 Products by Revenue
```sql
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
```

![Top Products](Top_10_Produkte_nach_Umsatz.png)

**Insight:**  
Revenue is concentrated among a few top-performing products, with "Classic Cars" dominating the ranking.  
Higher revenue is not always driven by sales volume alone, but also by product pricing.

### Products Never Ordered
```sql
select
pr.productcode,
pr.productname
from products pr
left join orderdetails o using(productcode) 
where o.productcode is null;
```

![No Sales](Produkte_ohne_Verkaeufe.png)
**Insight:**  
Only one product has no sales, while all others are actively sold.

---

### Frequently Bought Product Combinations
```sql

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
```

![Product Combos](Produktkombinationen.png)

**Insight:**  
Several product pairs are frequently purchased together, with similar purchase counts across combinations.  
This suggests consistent buying patterns that can be used for cross-selling opportunities.

---

##  Order Analysis

### Monthly Revenue Comparison (2003 vs 2004)
```sql
select * ,
 (s2004.umsatz2004 - s2003.umsatz2003) as Differenz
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
```

![Monthly Comparison](Monatsvergleich_2003_vs_2004.png)
**Insight:**  
Revenue in 2004 is higher than in 2003 across most months.  
Strong growth is visible at the beginning of the year and during summer, with November as the peak month.  
December shows a slight decline in 2004.


---

##  Revenue Analysis

### Revenue per Customer
```sql

select
 kunde, umsatz_pro_kunde, gesamtumsatz,
 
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
```

![Customer Revenue](Umsatz_pro_Kunde.png)
**Insight:**  
Revenue is highly concentrated among a few top customers, with the top two customers contributing nearly 15% of total revenue.  
At the same time, a large group of mid-value customers provides a stable revenue base, although the business shows some dependency on high-value clients.


---

## 🛠️ Tools Used
- SQL (PostgreSQL)
- Data aggregation (SUM, AVG, COUNT)
- Joins (INNER JOIN, LEFT JOIN)
- Window functions
- Subqueries & CTEs

---


