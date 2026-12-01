--Выбрать дни недели, в которые почтовые отделения работают больше 8 часов.
SELECT den_nedeli, 
       vrem_nac_rab, 
       vrem_okon_rab
FROM grafik
WHERE (vrem_okon_rab::time - vrem_nac_rab::time) > INTERVAL '8 hours';

--Выбрать отделы почтовых отделений, которые обслуживают только физических лиц ипринимают заказные письма.
SELECT *
FROM otdeli
WHERE obs_fis_lic = true AND obs_yur_lic = false;

--Создать таблицу, содержащую данные 1 запроса с указанием времени начала иокончания работы, времени начала и окончания перерывов и данных об отделах.
DROP TABLE IF EXISTS tabli;
SELECT g.den_nedeli,
       g.vrem_nac_rab,
       g.vrem_okon_rab,
       g.vrem_nac_per,
       g.vrem_okon_per,
       o.kod_otdela,
       o.nazvanie,
       o.obs_fis_lic,
       o.obs_yur_lic,
       o.fun_otd
INTO tabli
FROM grafik g
JOIN otdeli o ON g.kod_otdela = o.kod_otdela
WHERE (g.vrem_okon_rab::time - g.vrem_nac_rab::time) > INTERVAL '8 hours';



--Добавить в созданную таблицу отделы, названия которых состоят из нескольких слов.
INSERT INTO tabli
(den_nedeli, vrem_nac_rab, vrem_okon_rab, vrem_nac_per, vrem_okon_per,
        kod_otdela, nazvanie, obs_fis_lic, obs_yur_lic, fun_otd)
SELECT g.den_nedeli, g.vrem_nac_rab, g.vrem_okon_rab, g.vrem_nac_per,
g.vrem_okon_per,
       o.kod_otdela, o.nazvanie, o.obs_fis_lic, o.obs_yur_lic, o.fun_otd
FROM grafik g
JOIN otdeli o ON g.kod_otdela = o.kod_otdela
WHERE o.nazvanie LIKE '% %';

--В созданной таблице для всех отделов, обслуживающих только юридических лиц,включить опцию обслуживания физических лиц.
UPDATE tabli
SET obs_fis_lic = true
WHERE obs_yur_lic = true AND obs_fis_lic = false;

--Удалить из созданной таблицы все отделы, перерыв в которых меньше получаса
DELETE FROM tabli WHERE vrem_nac_per IS NOT NULL AND
vrem_okon_per IS NOT NULL AND (vrem_okon_per::time without time zone
- vrem_nac_per::time without time zone) < INTERVAL '30 minutes';


--Посчитать количество отделов, обслуживающих только юридических лиц, и отделов,обслуживающих все категории клиентов в каждый из дней недели.
SELECT den_nedeli,
       COUNT(CASE WHEN obs_yur_lic = true AND obs_fis_lic = false THEN 1 END) AS tolko_yur_lica,
       COUNT(CASE WHEN obs_fis_lic = true AND obs_yur_lic = true THEN 1 END) AS vse_kategorii
FROM tabli
GROUP BY den_nedeli
ORDER BY den_nedeli;